# Common input checks and millimetre-based vector drawing for linked figure examples.
suppressPackageStartupMessages(library(grid))
checked <- function(ok,msg) if (!isTRUE(ok)) stop(msg,call.=FALSE)
ordered_ids <- function(x) sort(unique(as.character(x)),method="radix")
read_fields <- function(file,fields,keys,unique_keys=keys) {
  d <- read.delim(file,encoding="UTF-8",check.names=FALSE,colClasses="character",comment.char="",quote="",
                  fill=FALSE,na.strings=c("","NA"),stringsAsFactors=FALSE)
  checked(!anyDuplicated(names(d)) && all(fields %in% names(d)) && nrow(d)>0 &&
            identical(rownames(d),as.character(seq_len(nrow(d)))),paste("Required TSV columns:",paste(fields,collapse=", ")))
  d <- d[,fields,drop=FALSE]
  checked(all(validUTF8(unlist(d,use.names=FALSE))),"Use UTF-8 TSV input.")
  d[] <- lapply(d, enc2utf8)
  x <- unlist(d[keys],use.names=FALSE)
  checked(!anyNA(x) && all(nzchar(x)) && all(x==trimws(x)) && !any(grepl("[[:cntrl:]]",x)),
          "Invalid key. Check missing IDs, whitespace and control characters.")
  checked(!anyDuplicated(d[unique_keys]),paste("Duplicate key:",paste(unique_keys,collapse=" + ")))
  d
}
numeric_field <- function(x,missing=FALSE,lo=0,hi=Inf) {
  v <- suppressWarnings(as.numeric(x))
  checked(all((missing & is.na(x)) | (is.finite(v) & v>=lo & v<=hi)),
          paste("Expected",if (missing) "NA or","finite values in",lo,"to",hi))
  v
}
write_tab <- function(x,file) write.table(x,file,sep="\t",quote=FALSE,row.names=FALSE,na="NA",fileEncoding="UTF-8")
script_path <- function() normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE)[1]))
new_bundle <- function(out,script=script_path()) {
  checked(!file.exists(out) || (dir.exists(out) && !length(list.files(out,all.files=TRUE,no..=TRUE))),
          "Use a new or empty output folder to keep earlier results intact.")
  for (s in c("source_data","scripts","qa")) checked(dir.create(file.path(out,s),recursive=TRUE,showWarnings=FALSE),"Cannot create bundle.")
  skill_root <- dirname(dirname(normalizePath(script)))
  provenance <- file.path(skill_root,"scripts","record_skill.R")
  if (file.exists(provenance) && file.exists(file.path(skill_root,"SKILL.md"))) {
    source(provenance,local=TRUE)
    record_skill(skill_root,out)
  }
  files <- c(script,file.path(dirname(script),"plate_core.R"))
  checked(all(file.copy(files,file.path(out,"scripts"))),"Cannot package source.")
  capture.output(sessionInfo(),file=file.path(out,"qa","session_info.txt"))
  function(x,name) write_tab(x,file.path(out,"source_data",paste0(name,".tsv")))
}
pdf_plate <- function(file,w,h,draw) {
  tmp <- tempfile(fileext=".pdf")
  if (capabilities("aqua")) {
    quartz(type="pdf",file=tmp,width=w/25.4,height=h/25.4,family="Arial")
  } else if (isTRUE(capabilities("cairo"))) {
    cairo_pdf(tmp,width=w/25.4,height=h/25.4,family="sans",onefile=TRUE)
  } else pdf(tmp,width=w/25.4,height=h/25.4,family="Helvetica",useDingbats=FALSE,onefile=TRUE)
  checked(dev.cur()!=1L,"No PDF device")
  tryCatch(draw(),finally=dev.off())
  checked(file.exists(tmp) && file.size(tmp)>0 && file.copy(tmp,file),"PDF was not saved.")
}
ink <- "#172F3C"
grayink <- "#485F6D"
rule <- "#CBD7DC"
blue <- "#166797"
gold <- "#B24C20"
up <- "#006D68"
down <- "#AA4024"
signed <- function(x,digits=1L) {
  f <- function(z) if(is.na(z)) "NA" else if(z==0) "0" else paste0(if(z>0) "+" else "",format(round(z,digits),trim=TRUE,scientific=FALSE))
  vapply(x,f,character(1),USE.NAMES=FALSE)
}
signed_col <- function(z) ifelse(z>0,up,ifelse(z<0,down,grayink))
mm <- function(z)unit(z,"mm")
yt <- function(y)unit(1,"npc")-mm(y)
# On Quartz, Arial drops many Chinese characters and some CJK families drop inequality symbols.
label_font <- function(s,fallback="") {
  if(!any(grepl("[\u2e80-\u9fff\uf900-\ufaff\uff00-\uffef]",enc2utf8(as.character(s)),perl=TRUE)))return(fallback)
  Sys.getenv("OMICS_CJK_FAMILY",if(isTRUE(capabilities("aqua")))"Hiragino Sans GB" else "sans")
}
label <- function(x,y,s,align="left",pt=7.5,bold=FALSE,col=ink,room=Inf,angle=0,italic=FALSE) {
  checked(length(s)==1L && !is.na(s) && is.finite(x) && is.finite(y),"Invalid label.")
  gp <- gpar(fontfamily=label_font(s),fontsize=pt,fontface=if(bold)"bold" else if(italic)"italic" else "plain",col=col)
  g <- textGrob(s,mm(x),yt(y),just=c(align,"centre"),gp=gp,rot=angle)
  width <- convertWidth(grobWidth(g),"mm",valueOnly=TRUE)
  if(width>room+.01)stop(sprintf("Label '%s' needs %.2f mm, only %.2f reserved. Reflow or use reversible keys.",s,width,room),call.=FALSE)
  grid.draw(g)
}
line_at <- function(x,y,x2,y2=y,col=rule,lw=.65,lty=1) {
  grid.segments(mm(x),yt(y),mm(x2),yt(y2),gp=gpar(col=col,lwd=lw,lty=lty,lineend="butt"))
}
box_at <- function(x,y,w,h,fill,stroke=NA,lw=.6) {
  grid.rect(mm(x),yt(y),mm(w),mm(h),just=c("left","centre"),gp=gpar(col=stroke,fill=fill,lwd=lw))
}
dot_at <- function(x,y,col=ink,diam=2,shape=16,stroke=col,lw=.6) {
  grid.points(mm(x),yt(y),pch=shape,size=mm(diam),gp=gpar(col=stroke,fill=col,lwd=lw))
}
tag <- function(x,y,letter,title,room=Inf) {
  label(x,y,letter,pt=10,bold=TRUE)
  label(x+5.1,y,title,pt=8.35,bold=TRUE,room=room)
}
linear <- function(a,b,lo,hi) {
  checked(is.finite(hi-lo) && hi>lo,"Invalid plotting range.")
  force(a);force(b);force(lo);force(hi)
  function(v)a+(b-a)*(v-lo)/(hi-lo)
}
palette_key <- function(x,y,items,step,colors) {
  for(i in seq_along(items)) {
    at <- x+step*(i-1)
    box_at(at,y,2.9,2.4,colors[i])
    label(at+3.9,y,items[i],pt=7.2,room=step-4.4)
  }
}
