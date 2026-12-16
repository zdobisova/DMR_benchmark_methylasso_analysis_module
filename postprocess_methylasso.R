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
    # Select and reorder the columns
    df <- df[, c(
        "chr", "start", "end",
        "diff", "FDR", "num.cpgs1"
    )]

    # Rename columns
    colnames(df) <- c(
        "chr", "start", "stop",
        "delta_M", "p_value", "nb_CpGs"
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