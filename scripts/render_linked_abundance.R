#!/usr/bin/env Rscript
# Rscript render_linked_abundance.R (--demo|pairs.tsv) new-output --primary=0.01 --cuts=0.001,0.01,0.1
# One sample per donor and site. The roster comprises recovered donor-site-taxon pairs.
root <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE)[1])))
source(file.path(root,"plate_core.R"))
fixture_pairs <- function() {
  set.seed(691)
  # Deliberate informative cluster sizes for a diagnostic, not a fitted simulation.
  samples <- function(i,site) {
    a <- site=="Site A";dense <- a && i<=8
    n <- if(dense)14 else if(a)2 else 4
    id <- sprintf("D%02d",i)
    tax <- sample(sprintf("Taxon %02d",1:22),n,prob=1/(1:22)^.55)
    pr <- if(dense).82 else if(a).07 else .37
    x <- ifelse(runif(n)<pr,10^runif(n,-4.35,-2.08),10^runif(n,-1.9,.15))
    u <- runif(n)
    st <- ifelse(u<.017,"missing",ifelse(u<.05,"below","measured"))
    upper <- ifelse(st=="below",sample(c(.003,.02),n,replace=TRUE),NA_real_)
    data.frame(site=site,donor_id=id,sample_id=paste0(substr(site,6,6),id),taxon_id=tax,
               state=st,abundance_pct=ifelse(st=="measured",signif(x,6),NA),bound_pct=upper)
  }
  d <- rbind(do.call(rbind,lapply(1:48,samples,site="Site A")),do.call(rbind,lapply(5:52,samples,site="Site B")))
  d$abundance_pct[which(d$state=="measured")[1:2]] <- c(0,.01)
  d
}
read_pairs <- function(file) {
  keys <- c("site","donor_id","sample_id","taxon_id","state")
  cols <- c(keys,"abundance_pct","bound_pct")
  d <- if(file=="--demo")fixture_pairs() else read_fields(file,cols,keys,c("site","donor_id","taxon_id"))
  d <- d[order(d$site,d$donor_id,d$taxon_id,method="radix"),]
  checked(length(unique(d$site))==2,"This comparative plate uses exactly two sites.")
  link <- unique(d[c("site","donor_id","sample_id")])
  checked(!anyDuplicated(link[c("site","donor_id")]) && !anyDuplicated(link$sample_id),
          "One sample per site and donor, each sample linked to one site and one donor. Resolve visits first.")
  d$abundance_pct <- numeric_field(d$abundance_pct,TRUE,0,100)
  d$bound_pct <- numeric_field(d$bound_pct,TRUE,0,100)
  checked(all(d$state %in% c("measured","below","missing")) &&
          all((d$state=="measured")==!is.na(d$abundance_pct)) &&
          all((d$state=="below")==!is.na(d$bound_pct)) && all(d$bound_pct[d$state=="below"]>0),
          "measured needs a percent, below needs a strict upper bound, missing needs neither.")
  checked(all(tapply(d$abundance_pct,d$sample_id,sum,na.rm=TRUE)<=100+1e-6),
          "Measured percentages sum above 100 in a sample. Check disjoint taxa, units and denominator.")
  d
}
classify <- function(d,t) {
  exact <- d$state=="measured"
  positive <- (exact & d$abundance_pct<=t) | (d$state=="below" & d$bound_pct<=t)
  unknown <- (d$state=="missing" | (d$state=="below" & d$bound_pct>t))
  data.frame(yes=as.integer(positive),possible=as.integer(positive | unknown),
             unknown=as.integer(unknown),n=rep(1L,nrow(d)),exact=as.integer(exact),
             exact_low=as.integer(exact & positive),tie=as.integer(exact & d$abundance_pct==t))
}
collapse_pairs <- function(calls,id) {
  f <- factor(id,levels=ordered_ids(id))
  ans <- as.data.frame(rowsum(as.matrix(calls),f,reorder=TRUE))
  ans$id <- rownames(ans)
  ans$lower <- ans$yes/ans$n;ans$upper <- ans$possible/ans$n
  rownames(ans) <- NULL
  ans
}
average_pair <- function(x) c(lower=sum(x$yes)/sum(x$n),upper=sum(x$possible)/sum(x$n))
average_equal <- function(x) c(lower=mean(x$lower),upper=mean(x$upper))
endpoint_boot <- function(w,B) {
  blank <- rep(NA_real_,4)
  if(!B || nrow(w)<2)return(rbind(blank,blank))
  sims <- replicate(B,{
    take <- sample.int(nrow(w),replace=TRUE)
    q <- w[take,]
    c(average_pair(q),average_equal(q))
  })
  # Each pair of quantiles describes one endpoint only. No joint region or site contrast.
  a <- t(apply(sims,1,quantile,c(.025,.975),names=FALSE))
  rbind(c(a[1,],a[2,]),c(a[3,],a[4,]))
}
analyze_pairs <- function(d,cuts,primary,B) {
  sites <- ordered_ids(d$site)
  all <- donors <- taxa <- influence <- matched <- list()
  for(t in cuts) {
    people <- list()
    for(site in sites) {
      q <- d[d$site==site,]
      calls <- classify(q,t)
      w <- collapse_pairs(calls,q$donor_id)
      h <- collapse_pairs(calls,q$taxon_id)
      people[[site]] <- w
      donors[[length(donors)+1]] <- data.frame(site,cut_pct=t,w)
      taxa[[length(taxa)+1]] <- data.frame(site,cut_pct=t,h)
      est <- rbind(average_pair(w),average_equal(w),average_equal(h))
      bo <- if(t==primary) endpoint_boot(w,B) else matrix(NA_real_,2,4)
      bo <- rbind(bo,rep(NA_real_,4));colnames(bo) <- c("lo_p025","lo_p975","hi_p025","hi_p975")
      colnames(est) <- c("lower","upper")
      all[[length(all)+1]] <- data.frame(site,cut_pct=t,weight=c("pair","donor","taxon"),
        donors=nrow(w),taxa=nrow(h),pairs=nrow(q),measured=sum(calls$exact),below=sum(q$state=="below"),
        missing=sum(q$state=="missing"),exact_low=sum(calls$exact_low),ties=sum(calls$tie),known_low=sum(w$yes),
        unresolved=sum(w$unknown),est,bo,row.names=NULL)
      if(t==primary && nrow(w)>1) {
        influence[[length(influence)+1]] <- data.frame(site,cut_pct=t,removed=w$id,
          pair_lower=(sum(w$yes)-w$yes)/(sum(w$n)-w$n),pair_upper=(sum(w$possible)-w$possible)/(sum(w$n)-w$n),
          donor_lower=(sum(w$lower)-w$lower)/(nrow(w)-1),donor_upper=(sum(w$upper)-w$upper)/(nrow(w)-1))
      }
    }
    a <- people[[1]];b <- people[[2]]
    ids <- intersect(a$id,b$id)
    a <- a[match(ids,a$id),];b <- b[match(ids,b$id),]
    matched[[length(matched)+1]] <- data.frame(site_1=sites[1],site_2=sites[2],cut_pct=t,shared_donors=length(ids),
      pairs_1=sum(a$n),pairs_2=sum(b$n),
      lower_1_minus_2=if(length(ids))mean(a$lower-b$upper) else NA_real_,
      upper_1_minus_2=if(length(ids))mean(a$upper-b$lower) else NA_real_)
  }
  bind <- function(x)if (length(x))do.call(rbind,x) else NULL
  a <- bind(all);a$primary <- a$cut_pct==primary
  delta <- do.call(rbind,lapply(cuts,function(t) {
    s <- a[a$site==sites[1] & a$cut_pct==t,];b <- a[a$site==sites[2] & a$cut_pct==t,]
    data.frame(site_1=sites[1],site_2=sites[2],cut_pct=t,weight=s$weight,
               lower_1_minus_2=s$lower-b$upper,upper_1_minus_2=s$upper-b$lower)
  }))
  list(d=d,sites=sites,cuts=cuts,t=primary,a=a,w=bind(donors),h=bind(taxa),influence=bind(influence),
       paired=bind(matched),delta=delta,colors=c(blue,gold),main=a[a$primary & a$weight=="pair",],B=B)
}
pct_range <- function(lo,hi,digits=1) {
  if(is.na(lo) || is.na(hi))return("NA")
  l <- formatC(100*lo,format="f",digits=digits)
  h <- formatC(100*hi,format="f",digits=digits)
  if(abs(lo-hi)<1e-12)l else paste0(l," to ",h)
}
pct_text <- function(val)format(val,digits=5,scientific=FALSE,trim=TRUE)
interval <- function(x,y,lo,hi,col,shape=21) {
  if(is.na(lo))return()
  line_at(x(lo),y,x(hi),y,col=col,lw=2.1)
  dot_at(x(hi),y,"white",2.6,shape,col,1.05)
  dot_at(x(lo),y,col,2.6,shape,col,.9)
}
ecdf_points <- function(z){
  d <- z$d
  logs <- log10(c(z$t,d$abundance_pct[d$state=="measured" & !is.na(d$abundance_pct) & d$abundance_pct>0]))
  lx <- floor(min(c(logs,log10(z$t)-.5)));hx <- ceiling(max(c(logs,log10(z$t)+.5)))
  curves <- list()
  for(s in z$sites){
    x <- d$abundance_pct[d$site==s & d$state=="measured"]
    if(!length(x))next
    f <- ecdf(x)
    v <- sort(unique(c(0,x,z$t,10^hx)))
    curves[[s]] <- data.frame(site=s,value_pct=v,cdf=f(v),exact_n=length(x))
  }
  list(lx=lx,hx=hx,curves=do.call(rbind,curves))
}
draw_ecdf <- function(z) {
  tag(3,33,"B","Abundance in the linked sample")
  label(3,38.6,"Measured pairs only   /   cumulative share (%)",pt=7.15,col=grayink,room=82)
  u <- z$curve
  lx <- u$lx;hx <- u$hx
  xx <- linear(16,84,lx-1,hx);yy <- linear(78,44,0,1)
  for(t in 0:4/4){
    line_at(16,yy(t),84);label(14.1,yy(t),100*t,"right",pt=7.1)
  }
  line_at(16,44,16,78,col=grayink)
  line_at(16,78,84,col=grayink)
  for(i in seq_along(z$sites)){
    dat <- u$curves[u$curves$site==z$sites[i],]
    if(is.null(dat) || !nrow(dat))next
    x <- dat$value_pct
    xp <- xx(ifelse(x==0,lx-1,log10(x)))
    yp <- yy(dat$cdf)
    grid.lines(mm(rep(xp,each=2)[-1]),yt(head(rep(yp,each=2),-1)),
               gp=gpar(col=z$colors[i],lwd=1.35,lty=c("solid","32")[i],lineend="butt"))
    dot_at(xp[1],yp[1],z$colors[i],2.3,c(21,22)[i])
    dot_at(xx(log10(z$t)),yp[x==z$t],z$colors[i],3.2,c(21,22)[i],"white",.55)
  }
  if(is.null(u$curves))label(50,60,"No measured pairs","center",bold=TRUE)
  line_at(xx(log10(z$t)),43,xx(log10(z$t)),78,col=ink,lw=.72,lty=2)
  label(16,81.7,"0","center",pt=7)
  ticks <- seq(lx,hx,by=max(1L,ceiling((hx-lx+1)/6)))
  ticks <- ticks[abs(xx(ticks)-xx(log10(z$t)))>=10]
  for(t in ticks)label(xx(t),81.7,if(t< -3)paste0("1e",t) else pct_text(10^t),"center",pt=7)
  label(xx(log10(z$t)),81.7,pct_text(z$t),"center",pt=7.05,bold=TRUE,room=13)
  label(50,87,"Positive abundance on log scale (%)","center",pt=7.25)
}
draw_weight <- function(z){
  tag(91,33,"C",paste0("Share at or below ",pct_text(z$t),"%"),room=79)
  label(91,38.6,"All pairs   /   bounds (%) under three weightings",pt=7.15,col=grayink,room=85)
  xx <- linear(108,156,0,1)
  for(t in 0:4/4){
    line_at(xx(t),43,xx(t),78)
    label(xx(t),81.7,100*t,"center",pt=7.1)
  }
  for(k in 1:3){
    name <- c("pair","donor","taxon")[k]
    y <- 47.7+(k-1)*12.4
    label(91,y,c("Pair","Donor","Taxon")[k],bold=TRUE,pt=7.3)
    for(j in 1:2) {
      r <- z$a[z$a$primary & z$a$weight==name & z$a$site==z$sites[j],]
      yp <- y+c(-2,2)[j]
      interval(xx,yp,r$lower,r$upper,z$colors[j],c(21,22)[j])
      label(177,yp,pct_range(r$lower,r$upper),"right",pt=7.05,col=z$colors[j],room=19.2)
    }
  }
  label(91,87,"Filled = certain low. Open = possible low.",pt=7.15)
}
example_rows <- function(z){
  h <- z$h[z$h$cut_pct==z$t,]
  n <- aggregate(n~id,h,sum)
  ids <- head(n$id[order(-n$n,n$id,method="radix")],10)
  data.frame(taxon_id=ids,total_pairs=n$n[match(ids,n$id)],position=seq_along(ids))
}
main_pairs <- function(z,file){
  ids <- z$examples$taxon_id
  h <- 111+5.4*length(ids)+17
  pdf_plate(file,180,h,function(){
    grid.newpage()
    tag(3,5,"A","Recovered taxa linked to a donor sample")
    label(177,5,if(z$demo)"SIMULATED DATA" else "Positive roster only","right",pt=7.4,bold=TRUE,col=grayink)
    labs <- c("Donors","Taxa","Pairs","Measured","Below limit","Missing","Ties","Low / total","Unresolved")
    x <- c(42,55,67,86,106,122,132,154,177)
    for(i in seq_along(labs))label(x[i],11,labs[i],"right",pt=7.2,bold=TRUE)
    for(j in 1:2) {
      r <- z$main[j,];y <- 16.8+(j-1)*5.5
      if(j==1)box_at(3,y,174,5.5,"#F1F5F7")
      line_at(3,y,9.5,y,col=z$colors[j],lw=1.25,lty=c("solid","32")[j])
      dot_at(5.5,y,z$colors[j],2.8,c(21,22)[j])
      label(11,y,z$sites[j],pt=7.6,bold=TRUE,col=z$colors[j],room=19)
      vals <- c(r$donors,r$taxa,r$pairs,r$measured,r$below,r$missing,r$ties,paste0(r$known_low,"/",r$pairs),r$unresolved)
      for(i in seq_along(vals))label(x[i],y,vals[i],"right",pt=7.45,room=c(11,11,11,17,17,13,9,20,19)[i])
    }
    label(3,27.2,paste0("Cut = ",pct_text(z$t),"%. Low includes ties and upper limits at or below the cut. Unresolved includes missing pairs."),pt=7.2,col=grayink,room=172)
    draw_ecdf(z);draw_weight(z)
    line_at(3,91,177)
    label(3,96,"Most represented",pt=7.5,bold=TRUE,room=32)
    label(3,101.5,"Taxon",pt=7.25,col=grayink)
    for(j in 1:2){
      start <- c(37,110)[j]
      tag(start,96,c("D","E")[j],z$sites[j])
      label(start+67,96,"Low share (%)","right",pt=7.2,col=z$colors[j])
      label(start,101.5,"Low / N",pt=7.1,col=grayink)
      label(start+20,101.5,"?",pt=7.25,bold=TRUE)
      xx <- linear(start+28,start+65,0,1)
      for(t in c(0,.5,1))label(xx(t),101.5,t*100,"center",pt=7.1,col=grayink)
    }
    for(k in seq_along(ids)) {
      y <- 103.5+5.4*k
      if(k%%2==1)box_at(3,y,174,5.4,"#F3F6F7")
      label(3,y,ids[k],pt=7.35,room=32)
      for(j in 1:2){
        r <- z$h[z$h$id==ids[k] & z$h$site==z$sites[j] & z$h$cut_pct==z$t,]
        start <- c(37,110)[j]
        if(!nrow(r)) {
          label(start,y,"No eligible pairs",pt=7.15,col=grayink);next
        }
        label(start,y,paste0(r$yes,"/",r$n),pt=7.35,room=17)
        label(start+20.5,y,r$unknown,"center",pt=7.2,room=9)
        xx <- linear(start+28,start+65,0,1)
        line_at(xx(0),y,xx(1),y,col="#BCCCD4",lw=.9)
        interval(xx,y,r$lower,r$upper,z$colors[j],c(21,22)[j])
      }
    }
    line_at(3,h-14,177)
    label(3,h-10.3,"Rows ranked by pooled pair count, then ID. N = eligible pairs. ? = unresolved. Bounds allow either state.",pt=7.15,room=174)
    label(3,h-5.1,"These are abundance summaries among recovered taxa. Recovery probability requires a different denominator.",pt=7.1,col=grayink,room=174)
  })
}
contrast_table <- function(z) {
  a <- z$delta
  p <- z$paired
  m <- a[a$weight=="donor",]
  m$weight <- "matched"
  m$lower_1_minus_2 <- p$lower_1_minus_2
  m$upper_1_minus_2 <- p$upper_1_minus_2
  result <- rbind(a,m)
  result <- result[order(result$cut_pct,match(result$weight,c("pair","donor","taxon","matched"))),]
  result$decision <- with(result,ifelse(is.na(lower_1_minus_2),"unavailable",ifelse(lower_1_minus_2>0,"first higher",
                      ifelse(upper_1_minus_2<0,"second higher","direction unresolved"))))
  result
}
challenge <- function(z,file) {
  h <- 94+length(z$cuts)*21.8+15
  pdf_plate(file,180,h,function(){
    grid.newpage()
    tag(3,5,"A","Does the number of recovered taxa vary with low abundance?")
    label(177,5,if(z$demo)"SIMULATED DATA" else paste0("Cut = ",pct_text(z$t),"%"),"right",pt=7.3,bold=TRUE,col=grayink)
    w <- z$w[z$w$cut_pct==z$t,]
    n <- max(w$n)
    yy <- linear(46,16,0,1)
    for(i in 1:2) {
      s <- z$sites[i]
      a <- w[w$site==s,]
      a <- a[order(a$n,a$lower,a$upper,a$id,method="radix"),]
      x0 <- c(16,105)[i]
      pitch <- 68/nrow(a)
      x <- x0+pitch*(seq_len(nrow(a))-.5)
      label(x0,11,s,bold=TRUE,col=z$colors[i],room=30)
      label(x0+68,11,paste(nrow(a),"donors"),"right",pt=7.15,col=grayink)
      for(t in 0:4/4){
        label(x0-1.8,yy(t),t*100,"right",pt=7.05)
        line_at(x0,yy(t),x0+68)
      }
      label(x0-12,31,"Low share (%)","center",angle=90,pt=7.3)
      line_at(x,yy(a$lower),x,yy(a$upper),col=z$colors[i],lw=.8)
      sz <- min(2.4,max(.45,pitch*1.04))
      dot_at(x,yy(a$upper),"white",sz,c(21,22)[i],z$colors[i],.65)
      dot_at(x,yy(a$lower),z$colors[i],sz,c(21,22)[i],z$colors[i],.65)
      line_at(x0,61,x0+68,col=grayink)
      y <- linear(61,50,0,n)
      label(x0-12,55.5,"Taxa","center",angle=90,pt=7.15)
      for(k in unique(c(0,n,min(a$n),max(a$n)))) {
        if(k>0 && k<n && (abs(y(k)-y(n))<3 || abs(y(k)-y(0))<3))next
        label(x0-1.8,y(k),k,"right",pt=7.05)
        if(k>0)line_at(x0,y(k),x0+68)
      }
      box_at(x-pitch*.43,(61+y(a$n))/2,pitch*.86,61-y(a$n),fill=z$colors[i])
      key <- rle(a$n)
      if(length(key$values)<=4){
        start <- x0+pitch*(cumsum(key$lengths)-key$lengths/2)
        for(k in seq_along(start)) {
          msg <- sprintf("%d x %d",key$lengths[k],key$values[k])
          if(pitch*key$lengths[k]>=nchar(msg)*1.37)label(start[k],63.8,msg,"center",pt=7.05)
        }
      }
    }
    label(3,69,paste0("At ",pct_text(z$t),"%, one column per donor, sorted by yield then bound. Strip labels give donors x recovered taxa per donor."),pt=7.05,col=grayink,room=174)
    line_at(3,72.2,177)
    tag(3,76,"B","How does the contrast change with weighting and threshold?")
    label(3,81.8,paste0(z$sites[1]," minus ",z$sites[2]," in percentage points. Matched rows use ",z$paired$shared_donors[1]," shared donors with equal weight."),pt=7.25,room=173)
    t <- z$contrasts
    limit <- min(100,ceiling(max(c(10,100*abs(t$lower_1_minus_2),100*abs(t$upper_1_minus_2)),na.rm=TRUE)/10)*10)
    xx <- linear(57,141,-limit,limit)
    label(3,88.2,"Cut (%)",pt=7.25,bold=TRUE)
    label(21,88.2,"Weighting",pt=7.25,bold=TRUE)
    label(177,88.2,"Bounds (pp)","right",pt=7.25,bold=TRUE)
    for(v in seq(-limit,limit,length.out=5)){
      label(xx(v),88.2,signed(v),"center",pt=7.1,col=if(v==0)ink else grayink)
      line_at(xx(v),91,xx(v),h-15,col=if(v==0)ink else rule,lty=if(v==0)2 else 1)
    }
    for(i in seq_len(nrow(t))){
      r <- t[i,];y <- 94+(i-1)*5.45
      k <- (i-1)%%4+1
      if(k==1) {
        label(3,y+5.45,pct_text(r$cut_pct),pt=7.35,bold=r$cut_pct==z$t,room=16)
        if(i>1)line_at(3,y-2.72,177)
        if(r$cut_pct==z$t)label(3,y+10.9,"primary",pt=7.1,col=grayink)
      }
      col <- switch(r$decision,"first higher"=z$colors[1],"second higher"=z$colors[2],grayink)
      label(21,y,c("Pair","Donor","Taxon","Matched donors")[k],pt=7.25,bold=k==2,room=32)
      l <- 100*r$lower_1_minus_2;u <- 100*r$upper_1_minus_2
      if(!is.na(l)){
        line_at(xx(l),y,xx(u),y,col=col,lw=1.7)
        line_at(xx(c(l,u)),y-1,xx(c(l,u)),y+1,col=col,lw=1.15)
        label(177,y,paste(signed(l),"to",signed(u)),"right",pt=7.3,col=col,room=32)
      } else label(177,y,"No shared donors","right",pt=7.15,col=grayink)
    }
    line_at(3,h-14,177)
    label(3,h-10,"Bounds allow every unresolved pair to fall on either side of the cut. They describe missing information only.",pt=7.2,room=174)
    label(3,h-5,"An interval spanning zero cannot establish the direction. Sampling uncertainty is separate.",pt=7.2,col=grayink,room=174)
  })
}
paired_detail <- function(z) {
  a <- z$w[z$w$site==z$sites[1] & z$w$cut_pct==z$t,]
  b <- z$w[z$w$site==z$sites[2] & z$w$cut_pct==z$t,]
  ids <- ordered_ids(intersect(a$id,b$id))
  if(!length(ids))return(NULL)
  a <- a[match(ids,a$id),];b <- b[match(ids,b$id),]
  lo <- a$lower-b$upper;hi <- a$upper-b$lower
  n <- length(ids)
  data.frame(key=sprintf("D%03d",seq_along(ids)),donor_id=ids,
    site_1=z$sites[1],site_2=z$sites[2],n1=a$n,n2=b$n,low1=a$yes,low2=b$yes,unknown1=a$unknown,unknown2=b$unknown,
    L1=a$lower,U1=a$upper,L2=b$lower,U2=b$upper,delta_lower=lo,delta_upper=hi,
    matched_without_lower=if(n>1)(sum(lo)-lo)/(n-1) else NA,
    matched_without_upper=if(n>1)(sum(hi)-hi)/(n-1) else NA)
}
shared_taxa <- function(z) {
  parts <- lapply(z$sites,function(s)z$d[z$d$site==s,])
  do.call(rbind,lapply(z$cuts,function(t) {
    calls <- lapply(parts,function(q)cbind(q[c("donor_id","taxon_id")],classify(q,t)[c("yes","possible")]))
    p <- merge(calls[[1]],calls[[2]],by=c("donor_id","taxon_id"),suffixes=c("1","2"))
    data.frame(cut_pct=t,site_1=z$sites[1],site_2=z$sites[2],matched_pairs=nrow(p),shared_donors=length(unique(p$donor_id)),
      excluded_1=nrow(parts[[1]])-nrow(p),excluded_2=nrow(parts[[2]])-nrow(p),
      L1=mean_safe_pairs(p$yes1),U1=mean_safe_pairs(p$possible1),L2=mean_safe_pairs(p$yes2),U2=mean_safe_pairs(p$possible2),
      delta_lower=mean_safe_pairs(p$yes1-p$possible2),delta_upper=mean_safe_pairs(p$possible1-p$yes2))
  }))
}
mean_safe_pairs <- function(v)if(length(v))mean(v) else NA_real_
paired_plate <- function(z,file) {
  q <- z$paired_detail
  n <- nrow(q);k <- ceiling(n/ceiling(n/30))
  h <- 45+6.05*k
  pdf_plate(file,180,h,function() {
    for (first in seq(1,n,by=k)) {
      grid.newpage()
      last <- min(n,first+k-1)
      label(3,5,sprintf("Matched donors   /   rows %d-%d of %d",first,last,n),pt=8.5,bold=TRUE,room=109)
      label(177,5,if(z$demo)"SIMULATED DATA" else paste0("Low at or below ",pct_text(z$t),"%"),"right",pt=7.3,bold=TRUE,col=grayink)
      label(3,11,paste0("Each site retains its own recovered taxa. Low threshold = ",pct_text(z$t),"%. Counts are certain low / total (+ unresolved)."),pt=7.1,room=173)
      h0 <- 17
      label(3,h0,"Key",pt=7.3,bold=TRUE)
      label(18,h0,z$sites[1],pt=7.3,bold=TRUE,col=z$colors[1],room=25)
      label(46,h0,z$sites[2],pt=7.3,bold=TRUE,col=z$colors[2],room=25)
      label(177,h0,"Difference (pp)","right",pt=7.25,bold=TRUE)
      xx <- linear(76,142,0,1)
      for(u in 0:4/4)label(xx(u),h0,paste0(u*100,"%"),"center",pt=7.05)
      show_count <- function(a,b,c)paste0(a,"/",b,if(c>0)paste0(" (+",c,")") else "")
      for(i in first:last) {
        y <- 23+(i-first)*6.05
        if(i%%2==0)box_at(3,y,174,6.05,"#F2F6F8")
        label(3,y,q$key[i],pt=7.2,room=14)
        label(18,y,show_count(q$low1[i],q$n1[i],q$unknown1[i]),pt=7.2,col=z$colors[1],room=27)
        label(46,y,show_count(q$low2[i],q$n2[i],q$unknown2[i]),pt=7.2,col=z$colors[2],room=27)
        line_at(76,y,142)
        interval(xx,y-1.15,q$L1[i],q$U1[i],z$colors[1],21)
        interval(xx,y+1.15,q$L2[i],q$U2[i],z$colors[2],22)
        span <- signed(100*c(q$delta_lower[i],q$delta_upper[i]))
        label(177,y,paste(unique(span),collapse=" to "),"right",pt=7.15,room=31)
      }
      line_at(3,h-21,177)
      label(3,h-16.4,paste0("Difference = ",z$sites[1]," minus ",z$sites[2],". Filled and open marks bound the low share. Donor keys are local to this page set."),pt=7.05,col=grayink,room=173)
      if(!is.null(z$strict)){
        r <- z$strict[z$strict$cut_pct==z$t,]
        label(3,h-10.3,paste0("Same donor and taxon   /   ",r$matched_pairs," pairs in ",r$shared_donors," donors. The two sites omit ",r$excluded_1," and ",r$excluded_2," records."),pt=7.15,room=172)
        label(3,h-5.4,if(r$matched_pairs)paste0("Under pair weighting on this subset, difference = ",
              paste(unique(signed(100*c(r$delta_lower,r$delta_upper))),collapse=" to ")," percentage points.") else "No joint donor-taxon support.",pt=7.15,room=172)
      } else {
        label(3,h-9.2,"Site-specific taxa can differ. Use a common taxon roster only if IDs and measurement definitions are aligned.",pt=7.15,col=grayink,room=172)
      }
    }
  })
}

main_pairs_cli <- function(args) {
  strict <- "--shared-taxa" %in% args
  args <- args[args!="--shared-taxa"]
  value <- function(key,default="") {
    a <- args[startsWith(args,key)]
    checked(length(a)<=1,paste("Duplicate option",key))
    if(length(a))substring(a,nchar(key)+1) else default
  }
  rest <- args[!grepl("^--(primary|cuts|reps)=",args) & args!="--iid-donors"]
  checked(length(rest)==2,"Use --demo or a pairs TSV, a fresh output folder, --primary=P and --cuts=P1,P2,P3 in percent.")
  demo <- rest[1]=="--demo";out <- rest[2]
  t <- numeric_field(value("--primary=",if(demo)"0.01" else ""),FALSE,0,100)
  cuts <- sort(unique(numeric_field(strsplit(value("--cuts=",if(demo)"0.001,0.01,0.1" else ""),",",fixed=TRUE)[[1]],FALSE,0,100)))
  checked(t>0 && all(cuts>0) && t %in% cuts && length(cuts) %in% 2:6,"Include the primary cut among 2 to 6 distinct positive percent thresholds.")
  iid <- "--iid-donors" %in% args
  B <- numeric_field(value("--reps=",if(iid)"1500" else "0"),FALSE,0,100000)
  checked((B==0 && !iid) || (iid && B>=100 && B==as.integer(B)),"Bootstrapping requires --iid-donors and an integer repetition count of 100 to 100000.")
  d <- read_pairs(rest[1])
  if(iid) set.seed(32917)
  z <- analyze_pairs(d,cuts,t,B)
  z$demo <- demo;z$curve <- ecdf_points(z);z$examples <- example_rows(z)
  z$contrasts <- contrast_table(z)
  z$paired_detail <- paired_detail(z)
  if(strict) z$strict <- shared_taxa(z)
  write <- new_bundle(out)
  z$w <- z$w[order(z$w$site,z$w$cut_pct,z$w$n,z$w$lower,z$w$upper,z$w$id,method="radix"),]
  z$w$position <- ave(z$w$n,z$w$site,z$w$cut_pct,FUN=seq_along)
  write(z$d,"pairs");write(z$a,"estimates");write(z$w,"donors");write(z$h,"taxa")
  write(z$contrasts,"contrasts");write(z$paired,"matched")
  if(!is.null(z$paired_detail))write(z$paired_detail,"paired_donors")
  if(strict)write(z$strict,"shared_taxa")
  write(z$examples,"displayed_taxa")
  if(!is.null(z$curve$curves))write(z$curve$curves,"measured_ecdf")
  if(!is.null(z$influence))write(z$influence,"leave_one_donor_out")
  write(data.frame(site=z$sites,color=z$colors,shape=c(21,22)),"color_registry")
  writeLines(c(if(demo)"Simulation only. Not study results." else "Confirm completeness of the acquired pair roster and units from the source.",
   "One donor, site and taxon per row. One sample per donor and site. All percentage inputs are on 0-100.",
   "Low = measured <= cut or below a strict detection bound <= cut. Missing and other censored records are unresolved.",
   "Lower = certainly low / all. Upper = (certainly low + unresolved) / all. Equal donor and taxon weights first average within that ID.",
   "Output estimates and contrasts are fractions. The plot shows percentages and differences in percentage points.",
   "For two sites, the matched difference is the mean of the individual site 1 minus site 2 bounds over shared donors, each using their own recovered taxa.",
   "Matched donors can have different taxa at each site. Assumptions on timing, independently sampled units and assay comparability need source review.",
   "Within-site donor strips use separate yield sorting. For ID-aligned comparisons use paired-donors.pdf and paired_donors.tsv when shared donors exist.",
   if(strict)"Additional shared_taxa.tsv conditions on recovery in both sites for the same donor and taxon, weighting pairs equally." else NULL,
   "Measured-only ECDF includes genuine zeros at the separate zero position. Example taxa ordered by pooled total count then ID.",
   "Finite-roster bounds are not confidence intervals. Positive records alone do not estimate the probability of recovery.",
   if(iid)paste("Additional exploratory percentile intervals for each endpoint separately in estimates.tsv. Resample complete donors within each site at the primary cut only. No paired inference. Seed 32917, draws",B,". Fewer than two donors returns NA. Check cluster counts.") else "No independent sampling assumption or confidence intervals.",
   paste("Rscript scripts/render_linked_abundance.R",if(demo)"--demo" else "source_data/pairs.tsv","rebuilt",
      paste0("--primary=",t),paste0("--cuts=",paste(cuts,collapse=",")),if(iid)paste0("--iid-donors --reps=",B) else "",if(strict)"--shared-taxa" else "")),
   file.path(out,"qa","figure_contract.txt"))
  main_pairs(z,file.path(out,"linked-abundance.pdf"));challenge(z,file.path(out,"weighting.pdf"))
  if(!is.null(z$paired_detail))paired_plate(z,file.path(out,"paired-donors.pdf"))
  print(z$contrasts[z$contrasts$cut_pct==t,],row.names=FALSE)
}
main_pairs_cli(commandArgs(trailingOnly=TRUE))
