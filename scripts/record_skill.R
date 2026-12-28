# Record provenance when called by an installed skill or its own Git checkout.
record_skill <- function(skill, out) {
  helper <- file.path(skill,"scripts","skill_version.py")
  dest <- file.path(out,"qa","skill-version.json")
  manifest <- file.path(skill,"RELEASE.json")
  python <- Sys.which("python3")
  if (nzchar(python) && file.exists(helper)) {
    status <- system2(python, c(shQuote(helper), "--record", shQuote(dest)), stdout=FALSE)
    if (status != 0) warning("Skill revision is modified or unverified. Check the QA record before delivery.")
  } else if (file.exists(manifest) && !file.exists(file.path(skill,".git"))) {
    copied <- file.copy(manifest,file.path(out,"qa","skill-release-unverified.json"),overwrite=FALSE)
    warning(if (copied) "Release manifest copied without verification. Run skill_version.py before delivery."
            else "Cannot save skill release metadata. Verify the existing QA folder.")
  } else {
    warning("Skill revision unavailable. Record the standalone script's provenance separately.")
  }
}
