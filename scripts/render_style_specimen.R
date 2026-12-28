#!/usr/bin/env Rscript
# Reproducible synthetic omics figure for visual calibration. No study evidence.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2) stop("Usage: Rscript render_style_specimen.R <skill-dir> <output-dir>")
skill_dir <- normalizePath(args[1], mustWork = TRUE)
out <- args[2]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
for (sub in c("source_data", "scripts", "qa")) dir.create(file.path(out,sub),showWarnings=FALSE)
skill_root <- skill_dir
provenance <- file.path(skill_root,"scripts","record_skill.R")
if (file.exists(provenance) && file.exists(file.path(skill_root,"SKILL.md"))) {
  source(provenance,local=TRUE)
  record_skill(skill_root,out)
}
file.copy(file.path(skill_dir,"scripts/render_style_specimen.R"),file.path(out,"scripts/render_style_specimen.R"),overwrite=TRUE)
for (pkg in c("ggplot2", "patchwork", "jsonlite", "ragg")) {
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Missing package: ", pkg)
}
library(ggplot2)
library(patchwork)
source(file.path(skill_dir, "scripts/figure_style.R"))
style <- read_figure_style(file.path(skill_dir, "assets/figure-style.json"))
source_levels <- c("Resource A", "Resource B")
registry <- make_color_registry(source_levels, style)
write_color_registry(registry, file.path(out, "source_data/color_registry.tsv"), "resource")
set.seed(260905)
features <- paste("Module", LETTERS[1:8])
samples <- sprintf("G%02d", 1:24)
meta <- data.frame(sample_id = samples, source = rep(source_levels, each = 12))
prob <- rbind(c(.9,.8,.7,.65,.55,.5,.35,.25), c(.7,.75,.4,.55,.25,.45,.2,.3))
df <- expand.grid(sample_id = samples, feature = features, stringsAsFactors = FALSE)
df$source <- meta$source[match(df$sample_id, meta$sample_id)]
df$detected <- rbinom(nrow(df), 1, prob[cbind(match(df$source, source_levels), match(df$feature, features))])
df$x <- match(df$sample_id, samples)
df$y <- 9 - match(df$feature, features)
utils::write.table(df, file.path(out, "source_data/synthetic_plot_data.tsv"), sep = "\t", row.names = FALSE, quote = FALSE)
ann <- transform(meta, x = seq_along(samples), y = 8.85)
p_matrix <- ggplot(df, aes(x, y)) +
  geom_tile(aes(fill = factor(detected)), width = .89, height = .78) +
  scale_fill_manual(values = c("0" = "#E6E9EC", "1" = "#4F5B64"),
                    labels = c("Not detected", "Detected"), name = NULL) +
  geom_point(data = ann, aes(color = source), shape = 15, size = 2.1, show.legend = FALSE) +
  scale_color_manual(values = checked_colors(registry, ann$source)) +
  scale_x_continuous(breaks = c(1,6,12,18,24), labels = samples[c(1,6,12,18,24)],
                     limits = c(.4,24.6), expand = c(0,0)) +
  scale_y_continuous(breaks = 1:8, labels = rev(features), limits = c(.45,9.7), expand = c(0,0)) +
  annotate("text", x = c(6.5,18.5), y = 9.5, label = c("Resource A", "Resource B"),
           size = 7.5 / ggplot2::.pt, family = style$font_family, color = style$neutral$ink) +
  labs(x = "Simulated genome", y = NULL, title = "Functional repertoire", tag = "A") +
  theme_microbiome(style) +
  theme(axis.line = element_blank(), axis.ticks.y = element_blank(), legend.position = "bottom")

counts <- aggregate(detected ~ source + feature, df, sum)
counts$n <- aggregate(detected ~ source + feature, df, length)$detected
counts$p <- counts$detected / counts$n
# Wilson intervals for the independent synthetic genomes, used only for display calibration.
z <- qnorm(.975)
counts$center <- (counts$p + z^2/(2*counts$n))/(1+z^2/counts$n)
counts$half <- z*sqrt(counts$p*(1-counts$p)/counts$n+z^2/(4*counts$n^2))/(1+z^2/counts$n)
counts$lo <- pmax(0, counts$center-counts$half)
counts$hi <- pmin(1, counts$center+counts$half)
utils::write.table(counts, file.path(out, "source_data/synthetic_prevalence.tsv"), sep = "\t", row.names = FALSE, quote = FALSE)
counts$y <- 9-match(counts$feature,features) + ifelse(counts$source==source_levels[1], .13,-.13)
p_prev <- ggplot(counts, aes(p,y,color=source,shape=source)) +
  geom_segment(aes(x=lo,xend=hi,yend=y), linewidth=.3) +
  geom_point(size=1.6,stroke=.35) +
  scale_color_manual(values=checked_colors(registry,counts$source),name=NULL) +
  scale_shape_manual(values=c("Resource A"=16,"Resource B"=17),name=NULL) +
  scale_y_continuous(breaks=1:8,labels=NULL,limits=c(.45,9.7),expand=c(0,0)) +
  scale_x_continuous(breaks=c(0,.5,1),labels=c("0","50","100"),limits=c(0,1),expand=expansion(mult=c(.015,.015))) +
  labs(x="Prevalence (%)",y=NULL,title="Prevalence by resource",tag="B") +
  theme_microbiome(style) + theme(legend.position="bottom",axis.line.y=element_blank(),axis.ticks.y=element_blank())

# Schematic geometry is synthetic and does not represent a real operon.
starts <- c(1,3.3,6,8.3,10.3,13.4)
ends <- c(2.8,5.5,7.8,9.8,12.7,15.2)
loci <- expand.grid(gene=1:6, source=source_levels, stringsAsFactors=FALSE)
loci$start <- starts[loci$gene];loci$end <- ends[loci$gene]
loci$y <- ifelse(loci$source==source_levels[1],2,1)
loci$kind <- ifelse(loci$gene==3,"Focal region","Context")
utils::write.table(loci, file.path(out, "source_data/synthetic_loci.tsv"), sep = "\t", row.names = FALSE, quote = FALSE)
polys <- do.call(rbind,lapply(seq_len(nrow(loci)),function(i){
  a<-loci[i,]; data.frame(id=i,kind=a$kind,
    x=c(a$start,a$end-.3,a$end,a$end-.3,a$start),
    y=a$y+c(-.12,-.12,0,.12,.12))
}))
p_locus <- ggplot() +
  annotate("segment",x=c(0,0,8.3),xend=c(16,7.8,16),y=c(2,1,1),yend=c(2,1,1),linewidth=.22,color="#B7BDC2") +
  geom_polygon(data=polys,aes(x,y,group=id,fill=kind),color="white",linewidth=.15) +
  scale_fill_manual(values=c("Context"="#B5BDC3","Focal region"="#009E73"),name=NULL) +
  annotate("text",x=(starts+ends)/2,y=2.34,label=paste0("g",1:6),
           family=style$font_family,size=7.5/ggplot2::.pt,color=style$neutral$ink) +
  annotate("segment",x=7.8,xend=7.8,y=.72,yend=1.28,linewidth=.45,color=style$neutral$ink) +
  annotate("text",x=8.05,y=.53,label="Contig end",hjust=0,
           size=7.5/ggplot2::.pt,family=style$font_family) +
  scale_y_continuous(breaks=c(1,2),labels=rev(source_levels),limits=c(.35,2.7),expand=c(0,0)) +
  scale_x_continuous(breaks=c(0,4,8,12,16),limits=c(0,16),expand=c(.005,0)) +
  labs(x="Illustrative reference position (kb)",y=NULL,title="Coordinate context of a selected region (schematic)",tag="C") +
  theme_microbiome(style) + theme(axis.line.y=element_blank(),axis.ticks.y=element_blank(),legend.position="bottom")

fig <- p_matrix + p_prev + p_locus +
  plot_layout(design="AB\nCC", widths=c(1.8,1),heights=c(1.6,1)) +
  plot_annotation(caption="SIMULATED DATA    A–B show 12 independent genomes per resource with 95% Wilson intervals. C is schematic.",
                  theme=theme(plot.caption=element_text(family=style$font_family,size=7,hjust=0,color=style$neutral$ink)))
save_figure_pdf(fig,file.path(out,"omics_style_specimen.pdf"),180,135,style$font_family)
ggplot2::ggsave(file.path(out,"omics_style_specimen.png"),fig,device=ragg::agg_png,
               width=180,height=135,units="mm",dpi=300,bg="white")
if(requireNamespace("svglite",quietly=TRUE)) {
  ggplot2::ggsave(file.path(out,"omics_style_specimen.svg"),fig,device=svglite::svglite,
                 width=180,height=135,units="mm",bg="white")
}

# Test finite palette behavior and stable mappings: do not silently recycle/remap.
stopifnot(identical(checked_colors(registry,rev(source_levels)),registry))
stopifnot(inherits(try(checked_colors(registry,"Unknown"),silent=TRUE),"try-error"))
stopifnot(inherits(try(make_color_registry(letters[1:7],style),silent=TRUE),"try-error"))
stopifnot(length(unique(make_color_registry(letters[1:6],style)))==6L)
stopifnot(all(vapply(unlist(style$profiles),function(x) length(x)==1L,logical(1))))

if(requireNamespace("colorspace",quietly=TRUE)) {
  cols<-style$categorical
  views<-list(Normal=cols,Deuteranopia=colorspace::deutan(cols),
              Protanopia=colorspace::protan(cols),Tritanopia=colorspace::tritan(cols),
              Grayscale=colorspace::desaturate(cols))
  sw<-do.call(rbind,lapply(seq_along(views),function(i)
    data.frame(mode=names(views)[i],x=1:6,y=6-i,color=unname(views[[i]]))))
  p<-ggplot(sw,aes(x,y,fill=color))+geom_tile(width=.8,height=.54)+
    scale_fill_identity()+scale_x_continuous(breaks=1:6,labels=cols)+
    scale_y_continuous(breaks=1:5,labels=rev(names(views)))+
    labs(x=NULL,y=NULL,title="Palette diagnostics — compare actual marks as well")+
    theme_microbiome(style)+theme(axis.line=element_blank(),axis.ticks=element_blank())
  ggsave(file.path(out,"palette_diagnostics.png"),p,device=ragg::agg_png,width=180,height=78,units="mm",dpi=240)
}
capture.output(sessionInfo(),file=file.path(out,"qa/session_info.txt"))
writeLines(c("Synthetic calibration figure; not a biological analysis.",
             "Stable mapping, unknown-category rejection and finite-palette overflow checks passed.",
             "Palette simulations, when produced, are approximate diagnostics, not a certificate.",
             "Visually inspect the PDF at final size and the actual exported preview."),file.path(out,"qa/run_checks.txt"))
cat("Wrote synthetic omics specimen and style checks to",normalizePath(out),"\n")
