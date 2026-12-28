#!/usr/bin/env Rscript
# A small, fully crossed, two-group genome annotation table. See reading-checks.md.
# Rscript render_prevalence.R (--demo|calls.tsv) output-dir [matrix-first|estimate-first|narrow] [--independent]
library(grid)
args <- commandArgs(trailingOnly=TRUE)
independent <- "--independent" %in% args
args <- args[args != "--independent"]
if (!length(args) %in% 2:3) stop("Supply --demo or calls.tsv, an output directory and optionally a layout.")
demo <- args[1] == "--demo"
out <- args[2]
layout <- if (length(args)==3) match.arg(args[3], c("matrix-first","estimate-first","narrow")) else "matrix-first"
narrow <- layout=="narrow"
if (demo) {
  # Designed counterexamples for review. No measured results.
  calls <- c("11110???111110000000", "11111110100100010000", "10000001010000101101",
             "01110100011010??0101", "10101111111100110111", "00000000????????????",
             "00100?11001010000?01", "111111110101111?????")
  d <- expand.grid(genome_id=sprintf("G%02d",1:20), feature_id=paste("Module", LETTERS[seq_along(calls)]),
                   stringsAsFactors=FALSE)
  d$group <- rep(rep(c("Set A","Set B"), c(8,12)),length(calls))
  d$state <- unlist(strsplit(calls,"",fixed=TRUE))
  d$state[d$state=="?"] <- NA_character_
} else {
  d <- read.delim(args[1], encoding="UTF-8", colClasses="character", na.strings=c("NA",""), check.names=FALSE,
                  comment.char="", quote="", fill=FALSE)
}
keys <- c("genome_id","group","feature_id")
if (anyDuplicated(names(d)) || !all(c(keys,"state") %in% names(d))) stop("Expected genome_id, group, feature_id and state.")
d <- d[c(keys,"state")]
if (anyNA(d[keys]) || any(!nzchar(trimws(unlist(d[keys])))) ||
    any(trimws(unlist(d[keys]))!=unlist(d[keys]))) stop("Check missing IDs and surrounding whitespace.")
if (!all(is.na(d$state) | d$state %in% c("0","1"))) stop("state must be 1, 0 or NA.")
if (anyDuplicated(d[c("genome_id","feature_id")])) stop("Duplicate genome-feature record.")
ordered <- function(x) sort(unique(x), method="radix")
groups <- ordered(d$group)
features <- ordered(d$feature_id)
if (length(groups)!=2L || !length(features)) stop("This layout requires two groups and at least one feature.")
if (nrow(unique(d[c("genome_id","group")])) != length(unique(d$genome_id))) stop("Conflicting genome groups.")
ids <- lapply(groups,function(g) ordered(d$genome_id[d$group==g]))
genomes <- unlist(ids)
if (nrow(d)!=length(genomes)*length(features)) stop("Incomplete grid. Establish missing states explicitly from source.")
if (length(genomes)>32 || length(features)>if(narrow) 11 else 24) stop("Panel exceeds this example's capacity. Recompose without discarding records.")
d <- d[order(match(d$feature_id,features),match(d$genome_id,genomes)),]
d$state <- as.integer(d$state)
summary_rows <- do.call(rbind, lapply(features, function(f) do.call(rbind, lapply(groups, function(g) {
  x <- d$state[d$group==g & d$feature_id==f]
  n <- sum(!is.na(x))
  k <- sum(x==1, na.rm=TRUE)
  p <- if(n) k/n else NA_real_
  lo <- hi <- NA_real_
  if (independent && n) {
    z <- qnorm(.975)
    mid <- (k + z^2/2)/(n + z^2)
    half <- z * sqrt(n*p*(1-p) + z^2/4)/(n + z^2)
    lo <- max(0,mid-half)
    hi <- min(1,mid+half)
  }
  data.frame(feature_id=f, group=g, detected=k, assessed=n, unassessed=length(x)-n,
             proportion=p, lower=lo, upper=hi)
}))))
# Adapt this named mapping to an existing project registry before running.
hues <- setNames(c("#0072B2","#D55E00"),groups)
shapes <- c(16,17)
ink <- "#192B39"
mid <- "#465969"
font <- if (isTRUE(capabilities("aqua"))) "Arial" else "sans"
pitch <- 7.2
nr <- length(features)
w <- if(narrow) 89 else 180
block <- 25+pitch*nr
h <- (if(narrow) 2 else 1)*block + 12
mm <- function(x) unit(x,"mm")
Y <- function(y) mm(h-y)
# On Quartz, Arial drops many Chinese characters and some CJK families drop inequality symbols.
label_font <- function(s,fallback="") {
  if(!any(grepl("[\u2e80-\u9fff\uf900-\ufaff\uff00-\uffef]",enc2utf8(as.character(s)),perl=TRUE)))return(fallback)
  Sys.getenv("OMICS_CJK_FAMILY",if(isTRUE(capabilities("aqua")))"Hiragino Sans GB" else "sans")
}
txt <- function(x,y,s,align="left",pt=7.5,bold=FALSE,col=ink,room=Inf) {
  gp <- gpar(fontfamily=label_font(s,font),fontsize=pt,fontface=if (bold) "bold" else "plain",col=col)
  obj <- textGrob(s,mm(x),Y(y),just=c(align,"centre"),gp=gp)
  if (convertWidth(grobWidth(obj),"mm",valueOnly=TRUE)>room) {
    stop("Label too wide for this layout: ",s,". Increase reserved space or use a reversible display key.")
  }
  grid.draw(obj)
}
seg <- function(a,y,b,z=y,col="#D6DFE4",lw=.55) {
  grid.segments(mm(a),Y(y),mm(b),Y(z),gp=gpar(col=col,lwd=lw,lineend="butt"))
}
mark <- function(x,y,j) {
  grid.points(mm(x),Y(y),pch=shapes[j],size=mm(2.55),gp=gpar(col=hues[j],fill=hues[j]))
}
tile <- function(x,y,state,b=3,height=3) {
  fill <- if (is.na(state)) "white" else if (state==1) "#334D60" else "#E0E7EC"
  grid.rect(mm(x),Y(y),mm(b),mm(height),gp=gpar(fill=fill,col=NA))
  if (is.na(state)) seg(x-b*.43,y+height*.42,x+b*.43,y-height*.42,"#778996",.85)
}
rows <- function(top) top + 16.5 + (seq_len(nr)-1)*pitch
labels <- function(top) for(i in seq_len(nr)) txt(3,rows(top)[i],features[i],room=20)
heading <- function(x,top,tag,title) {
  txt(x,top+4.3,tag,pt=9,bold=TRUE)
  txt(x+5,top+4.3,title,pt=8.4,bold=TRUE)
}
matrix_panel <- function(x,width,top,tag) {
  heading(x,top,tag,"Annotations by genome")
  step <- (width-2)/length(genomes)
  for(j in 1:2) {
    start <- x+if(j==1) 0 else length(ids[[1]])*step+2
    span <- step*length(ids[[j]])
    txt(start+span/2,top+10,paste0(groups[j]," (",length(ids[[j]]),")"),"center",
        col=mid,room=span)
    seg(start,top+12.4,start+span,top+12.4,hues[j],1.2)
    for(k in seq_along(ids[[j]])) {
      states <- d$state[d$genome_id==ids[[j]][k]]
      for(i in seq_len(nr)) tile(start+(k-.5)*step,rows(top)[i],states[i],step*.85,4.7)
    }
  }
  legend_y <- top+block-5
  for(j in 1:3) {
    a <- x+c(1.6,19,41)[j]
    tile(a,legend_y,c(1,0,NA)[j])
    txt(a+2.6,legend_y,c("Detected","Not detected","Not assessed")[j],pt=7)
  }
}
estimates <- function(x,width,top,tag) {
  heading(x,top,tag,"Detection among assessed genomes (%)")
  a <- x+1.6
  b <- x+width-27.5
  ticks <- if(narrow) c(0,.5,1) else seq(0,1,.25)
  place <- function(v) a + (b-a)*v
  for(p in ticks) {
    seg(place(p),top+13.2,place(p),tail(rows(top),1)+3)
    txt(place(p),top+10,as.character(100*p),"center",pt=7,col=mid)
  }
  for(j in 1:2) {
    cx <- x+width-c(17.8,5.5)[j]
    mark(cx-4.6,top+10,j)
    txt(cx+1.1,top+10,groups[j],"center",pt=7,room=9)
    for(i in seq_len(nr)) {
      rec <- summary_rows[(i-1)*2+j,]
      y <- rows(top)[i]+c(-1.25,1.25)[j]
      if (rec$assessed>0) {
        if(independent) seg(place(rec$lower),y,place(rec$upper),y,hues[j],1.05)
        mark(place(rec$proportion),y,j)
      }
      value <- if(rec$assessed) paste0(rec$detected,"/",rec$assessed) else "NA"
      txt(cx,rows(top)[i],value,"center",pt=7.5,col=if(rec$assessed) ink else mid)
    }
  }
  txt(x,top+block-5,"Detected / assessed",pt=7)
  txt(x+width,top+block-5,"NA = none assessed","right",pt=7)
}
draw <- function() {
  grid.newpage()
  if (narrow) {
    labels(0)
    matrix_panel(24,62,0,"A")
    labels(block)
    estimates(24,62,block,"B")
  } else {
    labels(0)
    if(layout=="matrix-first") {
      matrix_panel(24,65,0,"A")
      estimates(96,81,0,"B")
    } else {
      estimates(24,81,0,"A")
      matrix_panel(112,65,0,"B")
    }
  }
  seg(3,h-11,w-3)
  if(demo) txt(3,h-7.2,"SIMULATED DATA",pt=7,bold=TRUE,col=mid)
  note <- if(independent) "95% Wilson intervals for independent genomes" else "Descriptive genome fractions"
  txt(if(narrow) 3 else w-3,if(narrow) h-3 else h-7.2,note,if(narrow) "left" else "right",pt=7,col=mid)
}
save_plot <- function() {
  temp <- tempfile(fileext=".pdf")
  if (isTRUE(capabilities("aqua"))) {
    quartz(type="pdf",file=temp,width=w/25.4,height=h/25.4,family=font)
  } else {
    cairo_pdf(temp,width=w/25.4,height=h/25.4,family=font)
  }
  if(dev.cur()==1L) stop("PDF device failed.")
  tryCatch(draw(), finally=dev.off())
  if(!file.exists(temp) || !file.size(temp)) stop("No PDF generated.")
  if (!file.copy(temp,file.path(out,"prevalence.pdf"),overwrite=TRUE)) stop("Could not write PDF.")
}
for (sub in c("source_data","scripts","qa")) dir.create(file.path(out,sub),recursive=TRUE,showWarnings=FALSE)
save_plot()
write_tsv <- function(x,name) write.table(x,file.path(out,"source_data",name),quote=FALSE,sep="\t",row.names=FALSE)
write_tsv(d,"calls.tsv")
write_tsv(summary_rows,"prevalence.tsv")
write_tsv(data.frame(domain="group", entity=groups, hex=unname(hues), pch=shapes),"color_registry.tsv")
script <- sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE)[1])
skill_root <- dirname(dirname(normalizePath(script)))
provenance <- file.path(skill_root,"scripts","record_skill.R")
if (file.exists(provenance) && file.exists(file.path(skill_root,"SKILL.md"))) {
  source(provenance,local=TRUE)
  record_skill(skill_root,out)
}
copy <- file.path(out,"scripts","render_prevalence.R")
if(normalizePath(script)!=normalizePath(copy,mustWork=FALSE) && !file.copy(script,copy,overwrite=TRUE)) stop("Cannot package script.")
writeLines(c(if(demo) "Synthetic layout demonstration only." else "Genome annotation calls. Confirm scope from study records.",
             paste("Layout",layout, "width",w,"mm height",h,"mm"),
             "One column per genome in calls.tsv order within each group. NA excluded per feature.",
             if(independent) "Wilson 95% intervals assuming independent genomes." else "Descriptive only. No intervals.",
             paste("Rscript scripts/render_prevalence.R",if(demo) "--demo" else "source_data/calls.tsv",
                   "rebuild",layout,if(independent) "--independent" else ""),
             "Inspect the rendered PDF and check the key fractions against inputs."),
           file.path(out,"qa","figure_contract.txt"))
capture.output(sessionInfo(),file=file.path(out,"qa","session_info.txt"))
cat("Saved",layout,w,"x",h,"mm\n")
