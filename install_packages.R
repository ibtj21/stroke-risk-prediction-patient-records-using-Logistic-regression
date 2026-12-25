# Install the R packages used in this project (run once)
install.packages(c(
  "httr", "dplyr", "caret", "e1071", "corrplot", "car",
  "pROC", "ggplot2", "plumber", "rmarkdown"
))

# To knit the R Markdown to PDF, a LaTeX distribution is also needed:
# install.packages("tinytex"); tinytex::install_tinytex()
