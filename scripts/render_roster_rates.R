#!/usr/bin/env Rscript
# Compare reported row-level counts under explicit support and two weighting choices.
# Rscript render_roster_rates.R (--demo|rows.tsv) new-folder [--reference=n/N] [--metric=...] [--credit=...]
root <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE)[1])))
source(file.path(root,"plate_core.R"))

read_roster <- function(path) {
  cols <- c("stratum","total","positive","status")
  if(path=="--demo"){
    d <- data.frame(stratum=paste("Set",LETTERS[1:9]),
        total=c(260,1850,77,580,38,690,55,410,102),
        positive=c(NA,1681,44,539,38,568,NA,379,98),
        status=c("overlap","reported","reported","reported","reported","reported","unknown","reported","reported"))
  } else d <- read_fields(path,cols,"stratum")
  checked(all(d$status %in% c("reported","overlap","unknown","excluded","empty")),
          "Use reported, overlap, unknown, excluded or empty.")
  d$total <- numeric_field(d$total)
  d$positive <- numeric_field(d$positive,TRUE)
  ok <- d$status=="reported"
  checked(all(d$total==floor(d$total)) && all((d$total==0)==(d$status=="empty")) &&
          sum(d$total)<=2^52,"Non-negative integer totals required. Mark zero rows as empty.")
  checked(all(is.na(d$positive)==!ok) &&
          all(d$positive[ok]==floor(d$positive[ok]) & d$positive[ok]<=d$total[ok]),
          "Use integer counts within total on reported rows, NA on all other rows.")
  d[order(!ok,-d$total,d$stratum,method="radix"),,drop=FALSE]
}
rates <- function(d,ref) {
  ok <- d$status=="reported"
  k <- sum(ok);total <- sum(d$total)
  N <- sum(d$total[ok]);Y <- sum(d$positive[ok])
  pooled <- if(k)Y/N else NA_real_
  d$rate <- d$positive/d$total
  d$rate[!ok] <- NA_real_
  equal <- if(k)mean(d$rate[ok]) else NA_real_
  d$remaining <- d$total-d$positive
  d$weight <- d$rate_minus_equal_pp <- d$weight_minus_equal_pp <- d$contribution_pp <- d$omitted_rate <- d$omit_change_pp <- d$omitted_equal <- d$omitted_gap_pp <- rep(NA_real_,nrow(d))
  if(k) {
    d$weight[ok] <- d$total[ok]/N
    d$rate_minus_equal_pp[ok] <- 100*(d$rate[ok]-equal)
    d$weight_minus_equal_pp[ok] <- 100*(d$weight[ok]-1/k)
    d$contribution_pp[ok] <- (d$weight[ok]-1/k)*d$rate_minus_equal_pp[ok]
    checked(abs(sum(d$contribution_pp[ok])-100*(pooled-equal))<1e-8,"Weight decomposition does not balance.")
    if(k>1){
      d$omitted_rate[ok] <- (Y-d$positive[ok])/(N-d$total[ok])
      d$omit_change_pp[ok] <- 100*(d$omitted_rate[ok]-pooled)
      d$omitted_equal[ok] <- (sum(d$rate[ok])-d$rate[ok])/(k-1)
      d$omitted_gap_pp[ok] <- 100*(d$omitted_rate[ok]-d$omitted_equal[ok])
      d$omitted_gap_pp[ok & abs(d$omitted_gap_pp)<1e-10] <- 0
    }
  }
  gap <- 100*(pooled-equal)
  if(is.finite(gap) && abs(gap)<1e-10)gap <- 0
  d$reversal <- ifelse(!is.finite(d$omitted_gap_pp) | is.na(gap) | gap==0,NA,d$omitted_gap_pp*gap<0)
  reference <- NA_real_
  if(nzchar(ref)){
    checked(grepl("^[0-9]+/[1-9][0-9]*$",ref) && k>0,
            "Reference must be exact counts n/N with at least one reported row.")
    counts <- as.numeric(strsplit(ref,"/",fixed=TRUE)[[1]])
    checked(counts[1]==Y && counts[2]==total,
            "Supplied ratio does not match the stated sum of reported counts over all row totals. Reconcile the source before using this comparison.")
    reference <- Y/total
  }
  allrows <- data.frame(rows=nrow(d),row_total=total,reported_rows=k,reported_total=N,
            reported_positive=if(k)Y else NA_real_,remaining=if(k)N-Y else NA_real_,outside=total-N,
            reference=reference,pooled=pooled,equal=equal,pooled_minus_reference_pp=100*(pooled-reference),
            pooled_minus_equal_pp=gap)
  groups <- data.frame(category="All rows",rows=nrow(d),total=total,positive=if(k==nrow(d))Y else NA_real_)
  for(v in c("reported","overlap","unknown","excluded","empty")) {
    u <- d$status==v
    if(any(u))groups <- rbind(groups,data.frame(category=v,rows=sum(u),total=sum(d$total[u]),positive=if(v=="reported")Y else NA_real_))
  }
  list(a=allrows,d=d,groups=groups)
}
rcount <- function(x)if(is.na(x))"NA" else format(x,big.mark=",",scientific=FALSE,trim=TRUE)
rpp <- function(x) {
  if(is.na(x))return("NA")
  if(abs(x)<1e-10)return("0")
  sprintf(if(abs(x)<.0005)"%+.0e" else if(abs(x)<.005)"%+.3f" else "%+.2f",x)
}
rpct <- function(x)if(is.na(x))"NA" else sprintf("%.2f",100*x)
rcol <- function(x)if(is.na(x)||abs(x)<1e-10)grayink else signed_col(x)
axis_pp <- function(start,end,y,end_y,v) {
  lim <- max(pretty(c(0,abs(v)),n=3))
  if(lim<.01)lim<-.01
  x <- linear(start,end,-lim,lim)
  for(t in c(-lim,0,lim)){
    label(x(t),y,signed(t,5),"center",pt=7.1,col=grayink,room=(end-start)/2-1)
    line_at(x(t),y+2.2,x(t),end_y,col=if(t==0)grayink else rule,lw=if(t==0).83 else .45)
  }
  x
}
roster_plate <- function(z,out,metric,credit,demo) {
  a <- z$a;g <- z$groups;d <- z$d
  k <- a$reported_rows;n <- nrow(d)
  tick <- 6.05
  start <- max(37,14+4.6*nrow(g))+6
  per <- min(12,ceiling(n/ceiling(n/12)))
  mid <- start+16+per*tick+8
  h <- mid+15+per*tick+22
  pdf_plate(file.path(out,"roster-rates.pdf"),180,h,function(){
    for(idx in seq(1,n,by=per)){
      ii <- idx:min(idx+per-1,n);shown <- ii[ii<=k]
      grid.newpage()
      tag(3,5,"A","Which rows report both counts?")
      tag(94,5,"B",metric,77)
      for(j in seq_len(4))label(c(3,47,66.5,86)[j],11,c("Coverage","Rows","Total","Target")[j],
        if(j==1)"left" else "right",pt=7.5,bold=TRUE)
      line_at(3,13.5,86)
      for(j in seq_len(nrow(g))){
        at <- 16.7+(j-1)*4.6
        row <- g[j,]
        name <- c("All rows"="All listed",reported="Reported",overlap="Overlap flagged",unknown="Unknown",excluded="Excluded",empty="Empty")[[row$category]]
        label(3,at,name,bold=j==2,pt=7.45)
        for(t in 1:3){
          v <- row[[t+1]]
          label(c(47,66.5,86)[t],at,rcount(v),"right",pt=7.45,bold=j==2,col=if(is.na(v))grayink else ink,room=c(12,18,18)[t])
        }
      }
      label(94,11,"Basis",bold=TRUE)
      label(155,11,"Calculation","right",bold=TRUE)
      label(177,11,"Rate (%)","right",bold=TRUE)
      line_at(94,13.5,177)
      ref <- !is.na(a$reference)
      b <- c(if(ref)"Source ratio","Pooled rows","Equal rows")
      calc <- c(if(ref)paste0(rcount(a$reported_positive)," / ",rcount(a$row_total)),
                paste0(rcount(a$reported_positive)," / ",rcount(a$reported_total)),paste(k,"row rates"))
      p <- c(if(ref)a$reference,a$pooled,a$equal)
      for(j in seq_along(b)){
        y <- 16.7+4.6*(j-1)
        label(94,y,b[j],bold=b[j]=="Pooled rows",pt=7.45)
        label(155,y,calc[j],"right",pt=7.45,room=32)
        label(177,y,rpct(p[j]),"right",pt=7.55,bold=TRUE,col=if(b[j]=="Source ratio")grayink else ink)
      }
      y <- 18.3+length(b)*4.6
      label(94,y,paste("Pooled minus equal rows",rpp(a$pooled_minus_equal_pp),"pp"),bold=TRUE,col=rcol(a$pooled_minus_equal_pp),pt=7.6)
      if(ref)label(94,y+4.6,paste("Pooled minus source ratio",rpp(a$pooled_minus_reference_pp),"pp"),col=grayink,pt=7.3)
      tag(3,start,"C","Counts by row")
      tag(70,start,"D","Target rate (%)")
      tag(124,start,"E","Pooled shift if omitted (pp)")
      y <- start+6.5
      for(j in seq_len(4))label(c(3,36,51.5,67)[j],y,c("Row","Total","Target","Rest")[j],if(j==1)"left" else "right",pt=7.35,bold=TRUE)
      yr <- y+5.6+(seq_along(ii)-1)*tick
      for(j in seq_along(ii)){
        if(ii[j]>k)box_at(3,yr[j],174,tick,"#F7EEE2")
        else if(j%%2==0)box_at(3,yr[j],174,tick,"#F1F5F5")
      }
      xr <- linear(73,102,0,1)
      for(q in c(0,.5,1)){
        label(xr(q),y,100*q,"center",pt=7.2,col=grayink)
        if(length(shown))line_at(xr(q),y+2.1,xr(q),yr[length(shown)]+2.5,lw=.5)
      }
      xo <- axis_pp(126,160,y,if(length(shown))yr[length(shown)]+2.5 else y+2.5,d$omit_change_pp[seq_len(k)])
      for(j in seq_along(ii)){
        r <- d[ii[j],];at <- yr[j]
        label(3,at,r$stratum,pt=7.55,bold=TRUE,room=19)
        for(t in 1:3)label(c(36,51.5,67)[t],at,rcount(c(r$total,r$positive,r$remaining)[t]),"right",pt=7.4,room=14)
        if(r$status!="reported"){
          label(73,at,paste0("Outside paired counts  /  ",r$status),col=gold,pt=7.3);next
        }
        line_at(73,at,xr(r$rate),at,col="#84AFC4",lw=2.3)
        dot_at(xr(r$rate),at,blue,2.8,21)
        label(118,at,rpct(r$rate),"right",pt=7.5)
        v <- r$omit_change_pp
        line_at(xo(0),at,xo(v),at,col=rcol(v),lw=1.6)
        dot_at(xo(v),at,rcol(v),2.6,22)
        label(177,at,rpp(v),"right",pt=7.4,col=rcol(v),room=14.5)
      }
      label(3,start+13.5+per*tick,paste0("Rest = total minus target on reported rows. Shift compares the remaining pool with all ",k," reported rows."),pt=7.15,col=grayink,room=173)
      if(length(shown)){
        tag(3,mid,"F","Weight and rate vs equal rows")
        tag(94,mid,"G","Contribution (pp)")
        tag(140,mid,"H","Gap if omitted (pp)")
        y <- mid+6.6
        yr <- y+5.6+(seq_along(shown)-1)*tick
        ww <- max(d$weight[seq_len(k)]);lim <- min(1,max(pretty(c(0,ww),3)))
        wx <- linear(25,51,0,lim)
        for(j in seq_along(shown))if(j%%2==0)box_at(3,yr[j],174,tick,"#F1F5F5")
        for(q in c(0,lim/2,lim)){
          label(wx(q),y,paste0(format(100*q,trim=TRUE),"%"),"center",pt=7.05,col=grayink,room=11)
          line_at(wx(q),y+2.1,wx(q),tail(yr,1)+2.7,lw=.45)
        }
        line_at(wx(1/k),y+2.1,wx(1/k),tail(yr,1)+2.7,col=gold,lty=2,lw=1.1)
        label(3,y,"Row",bold=TRUE,pt=7.4)
        label(66,y,"Weight","right",bold=TRUE,pt=7.3)
        label(89,y,"Rate gap (pp)","right",bold=TRUE,pt=7.3)
        xc <- axis_pp(96,121,y,tail(yr,1)+2.7,d$contribution_pp[seq_len(k)])
        label(177,y,"Pooled minus equal","right",pt=7.15,col=grayink)
        for(j in seq_along(shown)){
          r <- d[shown[j],];at <- yr[j]
          label(3,at,r$stratum,pt=7.55,bold=TRUE,room=19)
          box_at(25,at,wx(r$weight)-25,2.35,"#6797B0")
          line_at(wx(1/k),at-1.9,wx(1/k),at+1.9,col=gold,lw=1.1)
          label(66,at,paste0(rpct(r$weight),"%"),"right",pt=7.35)
          label(89,at,rpp(r$rate_minus_equal_pp),"right",pt=7.35)
          v <- r$contribution_pp
          if(abs(v)>1e-10)box_at(min(xc(0),xc(v)),at,abs(xc(v)-xc(0)),2.6,rcol(v))
          else line_at(xc(0),at-1,xc(0),at+1,col=grayink,lw=1.2)
          label(137,at,rpp(v),"right",pt=7.35,col=rcol(v),room=14.5)
          rev <- isTRUE(r$reversal)
          if(rev){
            box_at(140,at,37,tick,"#F8E8D8")
            label(142,at,"Reversal",pt=7.15,col=ink,bold=TRUE)
          }
          label(177,at,rpp(r$omitted_gap_pp),"right",pt=7.5,col=rcol(r$omitted_gap_pp),bold=rev,room=14.5)
        }
      }
      label(3,h-21.9,"H repeats the pooled and equal-row calculations after removing the same row from both. A reversal changes the sign of the gap.",pt=7.2,col=grayink,room=174)
      label(3,h-17.2,paste0("Vertical mark = equal weight (",rpct(1/k),"%). Rate gap compares each row with the equal-row mean. pp = percentage points."),pt=7.2,col=grayink,room=174)
      label(3,h-12.4,"Contribution = (pooled weight minus equal weight) x rate gap. Contributions sum to the unrounded weighting difference.",pt=7.2,col=grayink,room=174)
      label(3,h-7.6,if(ref)"The source ratio repeats the supplied calculation. A missing target is not evidence of zero. Row totals may overlap." else "Both rates use reported rows only. Missing counts are unclassified. Totals may overlap across rows.",pt=7.2,col=grayink,room=174)
      label(3,h-3.1,sprintf("Rows %d-%d of %d",min(ii),max(ii),n),pt=7.1,bold=TRUE)
      label(177,h-3.1,if(demo)"SIMULATED DATA" else if(nzchar(credit))credit else "Descriptive analysis of reported summaries","right",pt=7.1,bold=TRUE,col=grayink,room=133)
    }
  })
}
main_roster <- function(args){
  option <- function(key,default){
    pre <- paste0("--",key,"=")
    val <- args[startsWith(args,pre)]
    checked(length(val)<=1,paste("Use a single",key))
    if(!length(val))return(default)
    substring(val,nchar(pre)+1)
  }
  metric <- option("metric","Target rates")
  credit <- option("credit","")
  ref <- option("reference","")
  tables <- "--tables-only" %in% args
  args <- args[!grepl("^--(metric|credit|reference)=",args) & args!="--tables-only"]
  checked(length(args)==2 && !any(grepl("[[:cntrl:]]",c(credit,metric))) && nzchar(metric),
          "Supply --demo or a TSV and a fresh folder. Optional --metric=..., --credit=..., --reference=n/N and --tables-only.")
  demo <- args[1]=="--demo";out <- args[2]
  checked(!demo || (!nzchar(credit) && !nzchar(ref)),"Do not attach real sources or a source ratio to simulated test data.")
  z <- rates(read_roster(args[1]),ref)
  write <- new_bundle(out)
  write(z$d[c("stratum","total","positive","status")],"input")
  write(z$d,"row_effects")
  write(z$a,"estimates")
  write(z$groups,"coverage")
  draw <- !tables && z$a$reported_rows>=2
  writeLines(c(if(demo)"Simulation only." else "Descriptive row counts. Confirm common definitions, source version, scope and duplicated records separately.",
    paste("Target:",metric),"One stratum per row. Only reported rows contribute to paired totals, rates, decomposition and leave-one-row-out checks.",
    "Overlap, unknown, excluded and empty rows retain totals but have no numerator. Do not interpret a row sum as a count of unique records.",
    "Pooled = sum(positive) / sum(total) among reported rows. Equal rows = arithmetic mean of their rates.",
    "Contribution (pp) = (row weight - 1/k) * (row rate - equal-row mean) * 100. Contributions add to pooled minus equal rows.",
    "Omit change (pp) = 100 * (pooled after dropping this row - original pooled). These changes do not add up and are not confidence intervals.",
    "Omitted gap (pp) reruns both weighting schemes after the same omission. Flag an opposite sign only for a nonzero original gap.",
    if(nzchar(ref))paste("Source ratio",ref,"was supplied explicitly. Ratio of reported numerators to all totals, for audit only."),
    if(!draw)"Tables only, requested or fewer than two rows with reported counts.",
    if(nzchar(credit))credit,
    paste("Rscript scripts/render_roster_rates.R",if(demo)"--demo" else "source_data/input.tsv","rebuilt",
          shQuote(paste0("--metric=",metric)),if(nzchar(credit))shQuote(paste0("--credit=",credit)) else "",
          if(nzchar(ref))paste0("--reference=",ref) else "",if(tables)"--tables-only"else"")),
    file.path(out,"qa","figure_contract.txt"))
  if(draw)roster_plate(z,out,metric,credit,demo)
  print(z$a,row.names=FALSE)
}
main_roster(commandArgs(trailingOnly=TRUE))
