# Run source("publish.R") from the project root in RStudio.
local({
  run <- function(tool, args, capture = FALSE) {
    x <- system2(tool, args, stdout = if (capture) TRUE else "")
    status <- if (capture) attr(x, "status") else x
    if (length(status) && status != 0) stop(tool, " failed. Check output above.")
    invisible(x)
  }
  git <- function(...) run("git", c(...), TRUE)
  verify <- "googlead414be1f47a14b9.html"
  url <- "https://mstanawut06.github.io/applied-analytics-lab/"
  files <- c("_quarto.yml", "index.qmd", "about.qmd", "articles.qmd", "tools.qmd",
             "styles.css", "posts", verify, "publish.R", ".gitignore")
  if (!all(file.exists(files))) stop("Missing: ", paste(files[!file.exists(files)], collapse=", "))
  if (!identical(git("branch","--show-current"), "main")) stop("Switch to main first.")
  if (!identical(tolower(git("remote","get-url","--push","origin")),
                 "https://github.com/mstanawut06/applied-analytics-lab.git")) stop("Check origin URL.")
  if (length(git("diff","--cached","--name-only"))) stop("Review existing staged files first.")
  run("quarto","render")
  out <- file.path("_site",verify)
  if (!file.exists(out) || !identical(unname(tools::md5sum(out)),unname(tools::md5sum(verify)))) stop("Check verification file.")
  sitemap <- readLines("_site/sitemap.xml", warn=FALSE)
  if (!any(grepl(url,sitemap,fixed=TRUE))) stop("Check sitemap URL.")
  pages <- c("index.html","articles.html","tools.html","about.html",sub("[.]qmd$", ".html",Sys.glob("posts/*/index.qmd")))
  for (p in pages) {
    html <- readLines(file.path("_site",p),warn=FALSE)
    if (!any(grepl("G-K3B0JMLGBD",html,fixed=TRUE))) stop("Check analytics in ",p)
  }
  run("git",c("status","--short","--untracked-files=all"))
  run("git",c("add","--dry-run","--",files))
  if (!interactive() || readline("Review files above, including posts. Type YES to commit and publish publicly: ") != "YES") stop("Cancelled before staging.")
  run("git",c("add","--",files))
  if (length(git("diff","--cached","--name-only"))) {
    run("git",c("commit","-m",shQuote(paste("Update website",Sys.Date()))))
  }
  run("git",c("push","origin","main"))
  run("quarto",c("publish","gh-pages","--no-render","--no-prompt"))
  message("Publish command completed. Check GitHub Pages deployment: ",url)
})
