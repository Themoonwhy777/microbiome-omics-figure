#!/usr/bin/env Rscript
# Rscript render_isolate_gain.R (--demo|calls.tsv) new-output-folder --max-k=3
# Expected coverage of observed features under uniform draws from a finite roster.
root <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE)[1])))
source(file.path(root,"plate_core.R"))
fixture_gain <- function(){
  set.seed(771)
  roster <- expand.grid(sample_id=sprintf("S%02d",1:18),species_id=paste0("Sp",LETTERS[1:4]),stringsAsFactors=FALSE)
  roster <- roster[1:55,]
  do.call(rbind,lapply(seq_len(nrow(roster)),function(i){
    s <- roster$sample_id[i]
    g <- roster$species_id[i]
    n <- if(i<=3)4 else sample(1:7,1,prob=c(.1,.21,.15,.24,.2,.07,.03))
    z <- expand.grid(isolate_id=paste(s,g,seq_len(n),sep="_"),feature_id=sprintf("F%03d",1:60),stringsAsFactors=FALSE)
    z$donor_id <- sprintf("D%02d",ceiling(as.integer(sub("S","",s))/2))
    z$sample_id <- s;z$species_id <- g
    p <- c(rep(1,10),runif(28,.18,.85),rep(0,22))
    if(g=="SpB")p[11:38] <- runif(28,.55,1)
    z$state <- rbinom(nrow(z),1,rep(p,each=n))
    if(i==1)z$state[1] <- NA
    if(i==2)z$state <- 0
    if(i==3)z$state <- rep(as.integer(1:60<=31),each=n)
    z
  }))
}
read_gain <- function(file){
  keys <- c("donor_id","sample_id","species_id","isolate_id","feature_id")
  d <- if(file=="--demo")fixture_gain() else read_fields(file,c(keys,"state"),keys,c("isolate_id","feature_id"))
  d <- d[order(d$sample_id,d$species_id,d$isolate_id,d$feature_id,method="radix"),c(keys,"state")]
  checked(!anyDuplicated(unique(d[keys[1:2]])$sample_id),"Sample maps to multiple donors.")
  checked(!anyDuplicated(unique(d[keys[1:4]])$isolate_id),"An isolate maps to multiple blocks.")
  checked(all(is.na(d$state) | d$state %in% c("0","1")),"Use 1 detected, 0 assessed absence, NA unassessed.")
  d$state <- as.integer(d$state)
  # Group by adjacent sorted keys without concatenating source IDs.
  change <- c(TRUE,d$sample_id[-1]!=head(d$sample_id,-1) | d$species_id[-1]!=head(d$species_id,-1))
  d$block <- sprintf("B%04d",cumsum(change))
  d
}
expect_k <- function(n,carriers,k){
  checked(k>=1 && k<=n && all(carriers>=0 & carriers<=n),"Invalid incidence or draw size.")
  miss <- n-carriers
  p <- rep(1,length(miss))
  ok <- miss>=k
  p[ok] <- -expm1(lchoose(miss[ok],k)-lchoose(n,k))
  sum(p)
}
mean_safe <- function(x)if(any(is.finite(x))) mean(x[is.finite(x)]) else NA_real_
gain_stats <- function(d,K){
  rows <- info <- occ <- list()
  sets <- split(seq_len(nrow(d)),d$block)
  for(id in names(sets)) {
    s <- d[sets[[id]],]
    n <- length(unique(s$isolate_id));p <- length(unique(s$feature_id))
    checked(nrow(s)==n*p,paste("Incomplete isolate-feature grid in",id,". Provide explicit NA for unassessed states."))
    bad <- anyNA(s$state)
    meta <- s[1,c("block","sample_id","species_id","donor_id")]
    meta$n <- n; meta$features_assessed_design <- p
    meta$unassessed <- sum(is.na(s$state))
    meta$reason <- if(bad)"unassessed" else if(n<K)"below_K" else "included"
    meta$union <- meta$single <- meta$partial <- meta$core <- NA_integer_
    if(!bad) {
      cts <- rowsum(matrix(s$state,ncol=1),factor(s$feature_id,levels=ordered_ids(s$feature_id)),reorder=TRUE)
      vec <- cts[,1]
      occ[[id]] <- data.frame(block=id,feature_id=rownames(cts),carriers=as.integer(vec),n=n)
      meta$union <- u <- sum(vec>0)
      meta$single <- if(n==1)0L else sum(vec==1)
      meta$partial <- sum(vec>1 & vec<n)
      meta$core <- sum(vec==n)
      vals <- seq_len(min(n,K))
      expected <- vapply(vals,function(k)expect_k(n,vec,k),numeric(1))
      checked(all(diff(expected)>=-1e-8) && all(expected<=u+1e-8) && abs(expected[1]-sum(vec)/n)<1e-7 &&
              (n>K || abs(tail(expected,1)-u)<1e-8),"Failed expectation identity.")
      rows[[id]] <- data.frame(meta[rep(1,length(vals)),],k=vals,expected=expected,
        increment=c(NA_real_,diff(expected)),missing_abs=u-expected,
        fraction=if(u>0)expected/u else NA_real_,
        loss=if(u>0)(u-expected)/u else NA_real_,row.names=NULL)
    }
    info[[id]] <- meta
  }
  bind <- function(l)if(length(l)){x <- do.call(rbind,l);rownames(x)<-NULL;x} else NULL
  blocks <- bind(info)
  curves <- bind(rows)
  out <- list()
  if(!is.null(curves))for(support in c("fixed","changing"))for(k in seq_len(K)) {
    r <- curves[curves$k==k & (support=="changing" | curves$n>=K),]
    if(!nrow(r))next
    for(weight in c("block","donor_id","species_id")){
      x <- split(seq_len(nrow(r)),r[[weight]])
      average <- function(v)mean_safe(vapply(x,function(i)mean_safe(v[i]),numeric(1)))
      out[[length(out)+1]] <- data.frame(support=support,k=k,weight=weight,blocks=nrow(r),
        donors=length(unique(r$donor_id)),species=length(unique(r$species_id)),groups=length(x),
        fraction_blocks=sum(r$union>0),fraction_groups=length(unique(r[[weight]][r$union>0])),
        expected=average(r$expected),increment=average(r$increment),fraction=average(r$fraction),
        loss=average(r$loss),missing_abs=average(r$missing_abs))
    }
  }
  list(blocks=blocks,incidence=bind(occ),curves=curves,stats=bind(out),K=K)
}
leave_out <- function(z) {
  a <- subset(z$curves,k==1 & reason=="included")
  if(!nrow(a))return(NULL)
  do.call(rbind,lapply(c("donor_id","species_id"),function(name){
    do.call(rbind,lapply(ordered_ids(a[[name]]),function(id){
      v <- a[a[[name]]!=id,]
      data.frame(excluded_type=name,excluded=id,remaining=nrow(v),usable=sum(v$union>0),
        single_loss=mean_safe(v$loss),missing_abs=mean_safe(v$missing_abs))
    }))
  }))
}
select_blocks <- function(z) {
  a <- subset(z$curves,k==1 & reason=="included" & union>0)
  o <- order(a$loss,a$block,method="radix")
  idx <- unique(round(seq(1,nrow(a),length.out=min(nrow(a),12))))
  a[o[idx],]
}
gain_plate <- function(z,out,demo) {
  K <- z$K
  a <- z$selected
  b <- z$blocks
  x <- z$stats
  ax <- subset(x,support=="fixed" & weight=="block")
  ay <- subset(x,support=="changing" & weight=="block")
  colors <- c("#CC783F","#C2DADE","#296A85")
  h <- 144+nrow(a)*5.4
  pdf_plate(file.path(out,"isolate-gain.pdf"),180,h,function(){
    grid.newpage()
    tag(3,5,"A","Sampling within a source sample and species")
    label(177,5,if(demo)"SIMULATED DATA" else "Observed collection only","right",pt=7.35,bold=TRUE,col=grayink)
    label(3,11,paste0(nrow(b)," blocks   /   ",sum(b$reason=="unassessed")," with incomplete calls   /   ",sum(b$reason=="below_K"),
      " below ",K," isolates   /   ",sum(b$reason=="included")," retained   /   ",sum(b$reason=="included" & b$union==0)," with empty union"),room=173)
    line_at(3,15,177)
    tag(3,20,"B","Mean fraction of the observed union")
    tag(91,20,"C","Absolute gain on a fixed roster")
    xx <- linear(18,82,1,K)
    low <- max(0,min(.6,floor(4*min(ax$fraction,ay$fraction))/4-.1))
    low <- if(low>=.5).5 else if(low>=.25).25 else 0
    yy <- linear(61,28,low,1)
    for(v in seq(low,1,by=if(low==.5).1 else .25)) {
      line_at(18,yy(v),82)
      label(15.6,yy(v),round(v*100),"right",pt=7.1)
    }
    label(4,44.5,"Coverage (%)","center",pt=7.25,angle=90)
    for(k in 1:K) label(xx(k),64.7,k,"center",pt=7.15)
    for(j in 2:1){
      v <- list(ax,ay)[[j]]
      col <- c(blue,gold)[j]
      line_at(xx(1:(K-1)),yy(v$fraction[-K]),xx(2:K),yy(v$fraction[-1]),col=col,lw=1.3,lty=j)
      dot_at(xx(1:K),yy(v$fraction),if(j==1)blue else "white",c(2.9,3.6)[j],c(21,22)[j],col,1)
    }
    dot_at(18,70,blue,2.9,21);label(21,70,sprintf("Fixed (%d)",ax$fraction_blocks[1]),pt=7.2)
    dot_at(45,70,"white",3.3,22,gold,1);label(48,70,"Changing roster",pt=7.2)
    label(18,75.5,"Isolates drawn per block",pt=7.2,col=grayink)
    labels <- c("k","All n","Used","Mean","Gain","Loss (%)")
    at <- c(95,108,122,140,156,177)
    for(j in seq_along(at))label(at[j],27,labels[j],"right",pt=7.35,bold=TRUE)
    for(k in 1:K) {
      y <- 27+5.25*k
      if(k%%2==1)box_at(91,y,86,5.25,"#EFF4F6")
      vals <- c(k,ay$blocks[k],ay$fraction_blocks[k],sprintf("%.2f",ax$expected[k]),
                if(k==1)"-" else sprintf("%.2f",ax$increment[k]),sprintf("%.1f",ax$loss[k]*100))
      for(j in seq_along(at))label(at[j],y,vals[j],"right",pt=7.25,col=if(j==5)blue else ink,room=c(5,12,12,16,14,19)[j])
    }
    label(91,63.4,"All n / used = changing blocks / nonempty.",pt=7.1,col=grayink,room=85)
    label(91,68.3,"Mean and gain count families on the fixed roster.",pt=7.1,col=grayink,room=85)
    label(91,73.2,"Loss uses only nonempty fixed blocks.",pt=7.1,col=grayink,room=85)
    line_at(3,79,177)
    tag(3,84,"D","Family occurrence")
    palette_key(40,84,c("Single","Some","All"),15.2,colors)
    tag(90,84,"E","Expected coverage by draw size (%)")
    label(3,90,"Block",pt=7.25,bold=TRUE)
    label(25,90,"n","right",pt=7.25,bold=TRUE)
    label(39,90,"Union","right",pt=7.25,bold=TRUE)
    label(43,90,"Composition",pt=7.25,bold=TRUE)
    step <- 87/K
    for(k in 1:K)label(90+(k-.5)*step,90,paste0("k = ",k),"center",pt=7.25,bold=TRUE)
    for(i in seq_len(nrow(a))) {
      y <- 90.9+i*5.4
      if(i%%2==1)box_at(3,y,84,5.4,"#F2F6F8")
      label(3,y,a$block[i],pt=7.25,room=16)
      label(25,y,a$n[i],"right",pt=7.25,room=7)
      label(39,y,a$union[i],"right",pt=7.25,room=12)
      pos <- 43
      f <- c(a$single[i],a$partial[i],a$core[i])/a$union[i]
      for(j in 1:3) {
        if(f[j]>0)box_at(pos,y,43*f[j],2.85,colors[j])
        pos <- pos+43*f[j]
      }
      vals <- z$curves$fraction[z$curves$block==a$block[i]]
      for(k in 1:K) {
        co <- rgb(colorRamp(c("#F4F7F7","#87BEC4"))(vals[k]),maxColorValue=255)
        box_at(90+(k-1)*step+.2,y,step-.4,5.05,co)
        label(90+(k-.5)*step,y,sprintf("%.1f",100*vals[k]),"center",pt=7.25)
      }
    }
    pos <- h-42
    line_at(3,pos-4,177)
    tag(3,pos,"F","Single-isolate loss by weighting")
    tag(90,pos,"G","Remove one group at a time")
    xx2 <- linear(35,70,0,1);xx3 <- linear(117,150,0,1)
    x0 <- subset(x,k==1 & support=="fixed")
    for(i in 1:3) {
      y <- pos+6.5*i
      label(3,y,sprintf("%s (%d)",c("Block","Donor","Species")[i],x0$fraction_groups[i]),pt=7.25,room=30)
      line_at(xx2(0),y,xx2(1),y,lw=1.1)
      line_at(xx2(0),y,xx2(x0$loss[i]),y,col=blue,lw=2.4)
      dot_at(xx2(x0$loss[i]),y,blue,2.45)
      label(85,y,sprintf("%.1f%%",100*x0$loss[i]),"right",pt=7.3)
      if(i<3){
        leave <- z$leave
        vals <- leave$single_loss[leave$excluded_type==c("donor_id","species_id")[i]]
        vals <- vals[is.finite(vals)]
        label(90,y,c("Donor","Species")[i],pt=7.25,room=24)
        if(length(vals)){
          r <- range(vals)
          line_at(xx3(0),y,xx3(1),y)
          line_at(xx3(r[1]),y,xx3(r[2]),y,col=gold,lw=1.3)
          dot_at(xx3(vals),rep(y,length(vals)),gold,1.8,21,"white",.35)
          label(177,y,sprintf("%.1f to %.1f%%",r[1]*100,r[2]*100),"right",pt=7.15,room=26)
        } else label(177,y,"No support","right",pt=7.15)
      }
    }
    label(90,pos+19.5,"Range of block means after omission.",pt=7.1,col=grayink,room=85)
    label(3,h-16.5,"F and G use nonempty blocks on the fixed roster. Parentheses count equally weighted units. Scales span 0-100%.",pt=7.05,col=grayink,room=174)
    label(3,h-10.3,"Examples span single-isolate loss ranks. Single = one carrier. Some = more than one but fewer than all.",pt=7.15,room=174)
    label(3,h-4,"Uniform draws without replacement. A larger observed union does not estimate unobserved families or activity.",pt=7.1,col=grayink,room=174)
  })
}
main_gain <- function(args){
  m <- grep("^--max-k=",args,value=TRUE)
  tables <- "--tables-only" %in% args
  args <- args[args!="--tables-only" & !grepl("^--max-k=",args)]
  checked(length(args)==2 && length(m)<=1,"Use input or --demo, a new directory and --max-k=K.")
  demo <- args[1]=="--demo";out <- args[2]
  K <- if(!length(m) && demo)4 else as.numeric(sub("^--max-k=","",m))
  checked(length(K)==1 && is.finite(K) && K>=2 && K==floor(K) && (tables || K<=6),"Supply a maximum draw size from 2 to 6. Larger sizes require --tables-only.")
  d <- read_gain(args[1])
  checked(K<=length(unique(d$isolate_id)),"Draw size exceeds the entire roster.")
  z <- gain_stats(d,K)
  write <- new_bundle(out)
  write(d,"calls");write(z$blocks,"blocks")
  if(!is.null(z$incidence))write(z$incidence,"incidence")
  if(!is.null(z$curves))write(z$curves,"expectations")
  if(!is.null(z$stats))write(z$stats,"summary")
  can <- any(z$blocks$reason=="included" & z$blocks$union>0)
  if(can) {
    z$selected <- select_blocks(z)
    z$leave <- leave_out(z)
    write(z$selected,"displayed_blocks");write(z$leave,"leave_one_out")
  }
  writeLines(c(if(demo)"Simulation only." else "Confirm the independent source roster and that every included isolate has comparable, complete calls.",
    "Blocks are sample by species. Input 1/0 means assessed detection/absence. Any NA excludes the block. Omitted features cannot be inferred.",
    "Expected union = sum over features of 1 - choose(n-carriers,k) / choose(n,k). Uniform isolate subsets without replacement.",
    "The denominator for a block is the observed union of ALL n eligible isolates. A zero union counts for absolute means, not percentages.",
    "Fixed roster requires n >= K. Changing roster requires n >= k. Gain at k compares k vs k-1 within each of the same blocks at k.",
    "Donor and species leave-one-out means remain block-weighted. They are influence checks, not confidence intervals.",
    "Averages over blocks, donors and species are separate. Weighted alternatives first average within each grouping ID.",
    "Displayed blocks occupy equally spaced ranks of single-isolate loss, ties by block ID. All blocks and original IDs are provided.",
    if(!can)"No eligible nonempty fixed block. No coverage figure was drawn. Use the exclusion table." else NULL,
    paste("Rscript scripts/render_isolate_gain.R",if(demo)"--demo" else "source_data/calls.tsv","rebuilt",paste0("--max-k=",K),if(tables)"--tables-only" else "")),
    file.path(out,"qa","figure_contract.txt"))
  if(!can){message("No nonempty fixed support. Returning the audited tables only.");return(invisible(NULL))}
  if(!tables)gain_plate(z,out,demo)
  print(subset(z$stats,support=="fixed" & weight=="block"),row.names=FALSE)
}
main_gain(commandArgs(trailingOnly=TRUE))
