#!/usr/bin/env Rscript
# Rscript render_annotation_profile.R (--demo|class-means.tsv) new-output-folder [--genus] [--credit=...]
# Descriptive comparisons of two additive measures. See references/worked-analyses.md.
root <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE)[1])))
source(file.path(root,"plate_core.R"))
fixture_profile <- function() {
  set.seed(827)
  d <- expand.grid(entity=sprintf("Group %02d",1:64),class=LETTERS[1:5],stringsAsFactors=FALSE)
  d$breadth <- rpois(nrow(d),rep(runif(64,1,18),5)*rep(c(1,.3,.7,1.5,.2),each=64))
  d$amount <- d$breadth + rbinom(nrow(d),4*d$breadth,runif(nrow(d),.02,.67))
  d$in_scope <- as.integer(!d$entity %in% sprintf("Group %02d",59:64))
  d
}
profile <- function(file) {
  keys <- c("entity","class")
  d <- if (file=="--demo") fixture_profile() else read_fields(file,c(keys,"amount","breadth","in_scope"),keys)
  d <- d[order(d$entity,d$class,method="radix"),]
  checked(all(d$in_scope %in% c(0,1)) && nrow(unique(d[c("entity","in_scope")]))==length(unique(d$entity)),
          "Use exactly one in_scope flag (0 or 1) per entity.")
  d$in_scope <- as.integer(d$in_scope)
  for (k in c("amount","breadth"))d[[k]] <- numeric_field(d[[k]],TRUE)
  # These can be different estimands, including a family count versus a multi-domain gene count.
  # Flag values for review without changing, clamping or deleting the reported values.
  d$check_units <- ifelse(is.na(d$amount) | is.na(d$breadth),"unavailable",
    ifelse((d$amount==0)!=(d$breadth==0),"one_zero",ifelse(d$breadth>d$amount+1e-6,"breadth_gt_amount","")))
  g <- ordered_ids(d$class)
  checked(length(g) %in% 2:5,"This plate supports 2 to 5 additive classes. Recompose for another count.")
  s <- d[d$in_scope==1,]
  ids <- ordered_ids(s$entity)
  n <- length(ids)
  checked(n>=3 && n<=999,"Use from 3 to 999 in-scope entities for this plate.")
  checked(nrow(s)==n*length(g) && !anyNA(s),"In-scope class grid incomplete. Resolve missing or unassessed values before summing.")
  mat <- function(x)matrix(x,nrow=n,byrow=TRUE,dimnames=list(ids,g))
  m <- mat(s$amount)
  b <- mat(s$breadth)
  rank1 <- function(y)rank(-round(y,8),ties.method="average")
  calc <- function(keep){
    u <- rowSums(m[,keep,drop=FALSE]); v <- rowSums(b[,keep,drop=FALSE])
    du <- rank1(u);dv <- rank1(v)
    data.frame(entity=ids,amount=u,breadth=v,amount_rank=du,breadth_rank=dv,shift=du-dv,row.names=NULL)
  }
  a <- calc(g)
  checked(length(unique(a$amount_rank))>1 && length(unique(a$breadth_rank))>1,
          "One main measure is constant. Use a distribution instead of a rank comparison.")
  # Equal weights for the eligible entities. No intervals from aggregate means.
  minus <- lapply(g,function(cl) {
    q <- calc(setdiff(g,cl)); q$excluded <- cl
    q$informative <- length(unique(q$amount_rank))>1 && length(unique(q$breadth_rank))>1
    q$direction <- if(!q$informative[1])"no variation" else ifelse(a$shift==0,"original tie",
                  ifelse(q$shift==0,"new tie",ifelse(sign(q$shift)==sign(a$shift),"same","reversed")))
    q
  })
  rankdiff <- do.call(cbind,lapply(minus,function(q)if(q$informative[1])q$shift else rep(NA_real_,n)))
  dimnames(rankdiff) <- list(ids,g)
  a$all_same <- ifelse(a$shift==0,NA,apply(sign(rankdiff)==sign(a$shift),1,all))
  w <- function(z)head(z,5)
  pos <- w(order(-a$shift,ids,method="radix")[seq_len(sum(a$shift>0))])
  neg <- w(order(a$shift,ids,method="radix")[seq_len(sum(a$shift<0))])
  # Reference rows near the top, middle and bottom of the load rank.
  keep <- c(pos,neg)
  ref <- integer(0)
  for(t in c(1,(n+1)/2,n)){
    pool <- setdiff(seq_len(n),c(keep,ref))
    if(length(pool))ref <- c(ref,pool[order(abs(a$amount_rank[pool]-t),abs(a$shift[pool]),ids[pool],method="radix")[1]])
  }
  a$selection <- "other";a$selection[pos] <- "gain";a$selection[neg] <- "loss";a$selection[ref] <- "anchor"
  ord <- order(a$amount_rank,ids,method="radix")
  a$plot_order <- match(seq_len(n),ord)
  stats <- do.call(rbind,lapply(c(list(a),minus),function(q) {
    ok <- length(unique(q$amount_rank))>1 && length(unique(q$breadth_rank))>1
    use <- a$shift!=0
    data.frame(excluded=if(is.null(q$excluded))"(none)" else q$excluded[1],entities=n,
               spearman=if(ok)cor(q$amount_rank,q$breadth_rank) else NA,
               initially_distinct=sum(use),same=if(ok)sum(sign(a$shift[use])==sign(q$shift[use])) else NA,
               reversed=if(ok)sum(a$shift[use]*q$shift[use]<0) else NA,tied=if(ok)sum(q$shift[use]==0) else NA)
  }))
  list(d=d,m=m,b=b,g=g,a=a,n=n,minus=do.call(rbind,minus),rd=rankdiff,ord=ord,
       selected=ord[a$selection[ord]!="other"],stats=stats,demo=file=="--demo")
}
# Cartesian scatter and rank displacements share selected entities and sign coding.
overview <- function(z) {
  a <- z$a;n <- z$n
  tag(3,5,"A","Annotation load and family breadth")
  tag(92.5,5,"B","Change in rank by family breadth")
  label(3,10.5,sprintf(if(z$genus)"%d of %d genera in scope   /   Spearman r = %.3f" else "%d of %d entities in scope   /   Spearman r = %.3f",n,length(unique(z$d$entity)),z$stats$spearman[1]),pt=7.35,col=grayink)
  dot_at(94,10.5,up,3.2,24)
  dot_at(125,10.5,down,3.2,25)
  dot_at(157,10.5,"#637F90",2.2,21)
  label(97,10.5,"Largest gains",col=up,bold=TRUE,pt=7.2)
  label(128,10.5,"Largest losses","left",col=down,bold=TRUE,pt=7.2)
  label(177,10.5,"Other rows","right",col=grayink,pt=7.2)
  ytop <- 15;bot <- 56
  at <- pretty(c(0,max(a$amount)),n=4);bt <- pretty(c(0,max(a$breadth)),n=4)
  xx <- linear(16,86,0,max(a$amount)*1.05);yy <- linear(bot,ytop,0,max(a$breadth)*1.05)
  sp <- max(1,abs(a$shift))
  sy <- pretty(c(-sp,sp),n=5);rng <- max(sy)
  sy <- sort(unique(c(sy,0)))
  rx <- linear(105,175,1,n);ry <- linear(bot,ytop,-rng,rng)
  for(t in bt[bt<=max(a$breadth)*1.05]){
    line_at(16,yy(t),86);label(14.5,yy(t),t,"right",pt=7,room=7)
  }
  for(t in at[at<=max(a$amount)*1.05]){
    line_at(xx(t),bot,xx(t),bot+1.2,col=grayink)
    label(xx(t),bot+3.4,t,"center",pt=7,room=10)
  }
  label(4.5,35.5,if(z$genus)"Breadth (class sums)" else "Families per unit","center",pt=7.45,angle=90)
  label(51,64,if(z$genus)"Load (class sums)" else "Annotations per unit","center")
  label(94,35.5,"Rank gain","center",pt=7.45,angle=90)
  label(140,64,"Rank by annotation load  (1 = largest)","center")
  for(t in sy){
    line_at(105,ry(t),175,col=if(t==0)grayink else rule,lw=if(t==0).95 else .55)
    label(103,ry(t),signed(t),"right",pt=7,room=7)
  }
  keys <- pretty(c(1,n),4);keys <- keys[keys>1+0.08*n & keys<n-.08*n]
  for(t in unique(c(1,keys,n))){
    line_at(rx(t),bot,rx(t),bot+1.1,col=grayink);label(rx(t),bot+3.4,t,"center",pt=7)
  }
  line_at(16,bot,86,col=grayink);line_at(16,bot,16,ytop,col=grayink)
  for(q in c(FALSE,TRUE)) {
    ids <- which((a$selection %in% c("gain","loss"))==q)
    if (!length(ids))next
    fill <- if(q)signed_col(a$shift[ids]) else "#637F90C0"
    shapes <- if(q)ifelse(a$shift[ids]>0,24,25) else 21
    dot_at(xx(a$amount[ids]),yy(a$breadth[ids]),fill,if(q)3.35 else 2.15,shapes,"white",.5)
    line_at(rx(a$amount_rank[ids]),ry(0),rx(a$amount_rank[ids]),ry(a$shift[ids]),
            col=if(q)fill else "#A1B5C0",lw=if(q)1 else .6)
    dot_at(rx(a$amount_rank[ids]),ry(a$shift[ids]),fill,if(q)3.15 else 1.95,shapes,"white",.45)
  }
  for (i in unique(c(which.max(a$shift),which.min(a$shift)))) {
    if(a$shift[i]==0)next
    side <- a$amount_rank[i]>(n+1)/2
    h <- rx(a$amount_rank[i])
    v <- ry(a$shift[i])
    label(h+if(side)-2.1 else 2.1,v,signed(a$shift[i]),if(side)"right" else "left",pt=7.4,bold=TRUE,col=signed_col(a$shift[i]))
  }
}
ledger <- function(z,rows,top,pitch,compact=FALSE) {
  a <- z$a;g <- z$g;ng <- length(g)
  label(3,top,"C",pt=10,bold=TRUE)
  label(8,top,"Composition",pt=8.35,bold=TRUE)
  palette_key(33,top,g,14.35,z$colors)
  tag(107,top,"D","Ranks",room=20)
  tag(135,top,"E","Omit one class",room=36)
  line_at(3,top+3.7,105);line_at(107,top+3.7,133);line_at(135,top+3.7,177)
  label(3,top+7.3,if(z$genus)"Genus" else "Entity",pt=7.4,bold=TRUE)
  label(37,top+7.3,"Load",pt=7.25,bold=TRUE)
  label(70.5,top+7.3,"Total","right",pt=7.15,col=grayink)
  label(74,top+7.3,"Breadth",pt=7.25,bold=TRUE)
  label(105,top+7.3,"Total","right",pt=7.15,col=grayink)
  for(i in 1:3)label(c(110.6,119.2,129.1)[i],top+7.3,c("Load","Fam.","Gain")[i],"center",pt=7.05,bold=TRUE)
  step <- 42/ng
  for(i in seq_len(ng))label(135+(i-.5)*step,top+7.3,g[i],"center",pt=7.15,bold=TRUE,room=step-.5)
  start <- top+10.3+pitch/2
  lim <- max(1,abs(z$rd),na.rm=TRUE)
  cell <- function(v) {
    if(is.na(v))return("#DCE1E2")
    if(v==0)return("#F1F3F4")
    ramp <- if(v>0) c("#F1F7F5","#88C9B9") else c("#FCF4EE","#EEA680")
    rgb(colorRamp(ramp)(sqrt(abs(v)/lim)),maxColorValue=255)
  }
  stacked <- function(x,y,width,v) {
    vals <- if(sum(v)>0)v/sum(v)*width else 0*v
    box_at(x,y,width,pitch*.52,"#E9EFF1")
    for(j in seq_along(v)){
      if(vals[j]>0)box_at(x,y,vals[j],pitch*.52,z$colors[j])
      x <- x+vals[j]
    }
  }
  for (k in seq_along(rows)) {
    i <- rows[k];y <- start+(k-1)*pitch
    if(k%%2==0)box_at(3,y,130,pitch,"#F4F7F8")
    if(a$selection[i] %in% c("gain","loss"))box_at(3,y,.85,pitch*.63,signed_col(a$shift[i]))
    label(5,y,a$entity[i],pt=7.25,italic=z$genus,room=31)
    stacked(37,y,23,z$m[i,])
    stacked(74,y,20,z$b[i,])
    label(70.5,y,sprintf("%.1f",a$amount[i]),"right",pt=7.25,room=10)
    label(105,y,sprintf("%.1f",a$breadth[i]),"right",pt=7.25,room=10)
    label(110.6,y,a$amount_rank[i],"center",pt=7.2,room=8.1)
    label(119.2,y,a$breadth_rank[i],"center",pt=7.2,room=8.1)
    label(129.1,y,signed(a$shift[i]),"center",pt=7.25,bold=TRUE,col=signed_col(a$shift[i]),room=8.4)
    for (j in seq_len(ng)) {
      v <- z$rd[i,j];x <- 135+(j-1)*step
      box_at(x+.2,y,step-.4,pitch-.4,cell(v))
      label(x+step/2,y,signed(v),"center",pt=7.05,room=step-.45)
    }
  }
  y <- start+(length(rows)-.5)*pitch
  line_at(3,y+1,177)
  if(compact){
    label(3,y+4.7,"All rows follow load rank. Colored marks identify the largest shifts in each direction.",pt=7.2,room=171)
  } else {
    label(3,y+4.7,"Largest gains and losses (up to five each) plus reference rows across the load ranks.",pt=7.2,room=171)
  }
  label(3,y+8.5,"Bars show class shares. Gain = load rank minus breadth rank. E gives the gain after each omission.",pt=7.2,col=grayink,room=173)
  if(anyNA(z$rd))label(3,y+12.3,"NA = constant measure after omission.",pt=7.05,room=100)
}
retention <- function(z,y) {
  b <- z$stats[-1,]
  tag(3,y,"F","Does the direction hold across the full set?")
  label(177,y,sprintf("%d of %d with different initial ranks",b$initially_distinct[1],z$n),"right",pt=7.2,col=grayink,room=73)
  name <- c("Omit","r (all rows)","Same","Tied","Reversed")
  x <- c(3,36,141,154,177)
  for(j in seq_along(x))label(x[j],y+5.6,name[j],if(j==1)"left" else "right",pt=7.15,bold=TRUE)
  cs <- c("#3F7393","#D5DEE3","#D48C42")
  palette_key(43,y+5.6,c("Same direction","New tie","Reversed"),28,cs)
  for(j in seq_len(nrow(b))) {
    v <- y+6.8+j*4.25
    label(3,v,b$excluded[j],pt=7.3,room=13)
    label(36,v,if(is.na(b$spearman[j]))"NA" else sprintf("%.3f",b$spearman[j]),"right",pt=7.25)
    h <- as.numeric(b[j,c("same","tied","reversed")])
    if(anyNA(h) || sum(h)==0){
      label(43,v,if(anyNA(h))"Constant measure" else "No initial differences",pt=7.2,col=grayink)
    } else {
      pos <- 43
      for(k in 1:3) {
        dx <- h[k]/sum(h)*84
        if(dx>0)box_at(pos,v,dx,2.7,cs[k])
        pos <- pos+dx
      }
    }
    for(k in 1:3)label(x[k+2],v,if(is.na(h[k]))"NA" else h[k],"right",pt=7.3)
  }
}

draw_profile <- function(z,out) {
  endnote <- function(h) {
    info <- if(z$demo)"SIMULATED DATA" else if(z$genus)"Genus-level class means" else "Descriptive comparison"
    label(3,h-3.3,info,pt=7.15,bold=TRUE,col=grayink,room=60)
    label(177,h-3.3,if(nzchar(z$credit))z$credit else
            "Ties use mean ranks. Omission is a sensitivity check.","right",pt=7.15,col=grayink,room=109)
  }
  h <- 70+10.3+length(z$selected)*5.75+if(anyNA(z$rd))21 else 17
  h <- h+17+4.25*length(z$g)
  pdf_plate(file.path(out,"profile.pdf"),180,h,function(){
    grid.newpage(); overview(z);ledger(z,z$selected,70,5.75);retention(z,h-17-4.25*length(z$g));endnote(h)
  })
  k <- ceiling(z$n/ceiling(z$n/38))
  hs <- 16+10.3+k*5+if(anyNA(z$rd))21 else 17
  pdf_plate(file.path(out,"all-entities.pdf"),180,hs,function(){
    for (i in seq(1,z$n,by=k)) {
      grid.newpage()
      last <- min(i+k-1,z$n)
      label(3,5,sprintf("All eligible %s   /   rows %d-%d of %d",if(z$genus)"genera" else "entities",i,last,z$n),pt=8.5,bold=TRUE)
      label(177,5,"Shared scales across pages","right",pt=7.3,col=grayink)
      ledger(z,z$ord[i:last],16,5,TRUE);endnote(hs)
    }
  })
}
main_profile <- function(args) {
  genus <- "--genus" %in% args
  credit <- sub("^--credit=","",grep("^--credit=",args,value=TRUE))
  checked(length(credit)<=1,"Use a single credit line.")
  credit <- if(length(credit))credit else ""
  args <- args[!grepl("^--credit=",args)]
  args <- args[args!="--genus"]
  checked(length(args)==2 && !((genus || nzchar(credit)) && args[1]=="--demo"),"Supply --demo or a TSV and a new directory. Optional --genus and --credit=... for real inputs.")
  z <- profile(args[1]);out <- args[2];z$genus <- genus
  z$credit <- credit
  flagged <- z$d[z$d$in_scope==1 & z$d$check_units!="",]
  if(nrow(flagged))message(nrow(flagged)," in-scope cells need a unit check. See source_data/unit_checks.tsv. Values preserved.")
  z$colors <- c("#9477AD","#EDBA57","#246B91","#4CAD8D","#B4544F")[seq_along(z$g)]
  write <- new_bundle(out)
  write(z$d,"input")
  write(flagged,"unit_checks")
  write(z$a[z$ord,],"profile")
  write(z$minus,"omission")
  write(z$stats,"sensitivity")
  write(data.frame(class=z$g,hex=z$colors),"color_registry")
  writeLines(c(if (z$demo)"Simulation. No biological results." else "Check additive units, class coverage and the eligible roster with the source.",
               "Sum the two metrics separately across classes within each eligible entity. Ties use average ranks (8 decimal places).",
               "Gain = rank by amount minus rank by breadth. Positive means a better rank for breadth.",
               "For each class, drop it for all eligible entities and rerank both metrics. NA if either residual measure is constant.",
               "Select up to 5 in each direction. Break equal gains by entity ID. Add remaining rows nearest load rank 1, middle and end.",
               "Anchor ties prefer smaller absolute shifts then ID. Full input and ranks are supplied. No uncertainty from aggregate means.",
               paste("Check units for",nrow(flagged),"in-scope cells with unequal zero states or breadth above amount. No ratio is assumed."),
               if(nzchar(credit))credit else NULL,
               paste("Rscript scripts/render_annotation_profile.R",if(z$demo)"--demo" else "source_data/input.tsv","rebuilt",if(genus)"--genus" else "",if(nzchar(credit))shQuote(paste0("--credit=",credit)) else "")),
             file.path(out,"qa","figure_contract.txt"))
  draw_profile(z,out)
  print(z$stats,row.names=FALSE)
}
main_profile(commandArgs(trailingOnly=TRUE))
