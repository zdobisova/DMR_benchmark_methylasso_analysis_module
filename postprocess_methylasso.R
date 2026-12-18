postprocess_methylasso <- function(input_file, output_file) {

    # Read the TSV file
    df <- read.delim(
        input_file,
        sep = "\t",
        header = TRUE,
        check.names = FALSE
    )
	
	#Columns natively exported by methylasso: 
	#chr	start	end	num.cpgs1	num.cpgs2	cov.score	meth1	meth2	diff	pvalue	FDR
	
    rename_map <- c(
        "num.cpgs1" = "numC",
        "num.cpgs2" = "numC2",
        "cov.score" = "cov_score",
        "meth1" = "mean_Meth1",
        "meth2" = "mean_Meth2",
        "diff" = "delta",
        "pvalue" = "p_value")

    for (old_name in names(rename_map)) {
        colnames(df)[colnames(df) == old_name] <- rename_map[[old_name]]}

    #SHUFFLING and filtering out numC2
    df <- df[, c("chr", "start", "end", "numC", "mean_Meth1", "mean_Meth2", "delta",
     "cov_score", "p_value", "FDR")]
     
     

    
    # Select and reorder the columns
    df <- df[, c(
        "chr", "start", "end",
        "diff", "FDR", "num.cpgs1"
    )]

    # Rename columns
    colnames(df) <- c(
        "chr", "start", "stop",
        "delta", "p_value", "numC"
    )

    # Save as a BED file
    write.table(
        df,
        file = output_file,
        sep = "\t",
        row.names = FALSE,
        col.names = TRUE,
        quote = FALSE
    )
}