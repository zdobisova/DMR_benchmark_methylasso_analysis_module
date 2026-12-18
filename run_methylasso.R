#PARSING ARGUMENTS 
library(argparse) 
options(warn = 1)
parser <- ArgumentParser(description = "Benchmarking entrypoint")

parser$add_argument("--output_dir", "-o", dest = "output_dir", type = "character",
  help = "output directory where files will be saved", default = getwd(), required = TRUE)
  
parser$add_argument("--name", "-n", dest = "name", type = "character",
  help = "name of the module", required = TRUE)
  
parser$add_argument("--data", "-d", dest = "data", type = "character",
  help = "input data file", required = TRUE)

parser$add_argument("--output", action = "append", default = character(0),
	help = "key=path, repeatable (e.g. data.neurons=/path/file)")

args <- parser$parse_args()



#INPUT FILE
input_dir <- tempfile(pattern = "dataset_") #create temporary extraction directory
dir.create(input_dir)
untar(tarfile = args$data,exdir = input_dir, tar = "internal") #input data is .tar.gz !!
print(list.files(input_dir, recursive = TRUE, full.names = TRUE, include.dirs = TRUE)) #for debugging 

#Recursively look for the 'methylasso' directory inside the archive (avoid issues with unzipping that includes a big 'neurons' directory at the root) 

dirs <- list.dirs(path = input_dir, recursive = TRUE, full.names = TRUE)
metilasso_dir <- dirs[basename(dirs) == "methylasso"]
if (length(metilasso_dir) != 1) {stop("Expected exactly one methylasso directory, found ",length(metilasso_dir))}

# Retrieve files inside the directory
files <- list.files(path = metilasso_dir, full.names = TRUE)




#GROUP NAMES
filenames <- tools::file_path_sans_ext(basename(files))
groups <- sub("[0-9]+$", "", filenames) #is a vector, one group per filename. just strips the numbers (=sample ids) at the end 

unique_groups <- unique(groups)
group1_name <- unique_groups[1]
group2_name <- unique_groups[2]

files_grp1 <- files[groups == group1_name]
files_grp2 <- files[groups == group2_name]


#OUTPUT PATH
#Because args$output currently looks like yamloutputid_actualpath 
output_file_path <- sub("^methods\\.called_DMRs=","",unlist(args$output))
output_dir <- dirname(output_file_path) 
raw_methylasso_output_dir <- paste0(output_dir, '/raw_methylasso_outputs/')

#RUNNING THE ANALYSIS 

#if (!requireNamespace("MethyLasso", quietly = TRUE)) {
#    stop("MethyLasso is missing from the software environment")}

# INSTALL METHYLASSO IF MISSING - remove in the final benchmark for reproducibility

#if (!requireNamespace("MethyLasso", quietly = TRUE)) {
#    message("Installing MethyLasso from source...")
#    message("Installation library: ", .Library)
#    install.packages("Methylasso/", repos = NULL, type = "source",lib = .Library)}

#if (!requireNamespace("MethyLasso", quietly = TRUE)) {
#    stop("MethyLasso installation failed")}
#message("MethyLasso version: ", packageVersion("MethyLasso"))


# NOW WITH CONCURRENCY PROTECTION 

status <- system2("bash", args = "install_methylasso.sh")

if (status != 0L) {stop("MethyLasso installation script failed")}
if (!requireNamespace("MethyLasso", quietly = TRUE)) {stop("MethyLasso installation failed")}
message("MethyLasso version: ", packageVersion("MethyLasso"))

#Check the input format 
for (file in files) {
    message("Inspecting file: ", file)

    df <- data.table::fread(
        file,
        nrows = 5,
        header = FALSE
    )

    print(df)
    print(sapply(df, class))
}



system2(command = "Rscript",
    args = c("Methylasso/MethyLasso.R", 
    		"-n1", group1_name, "-c1", shQuote(paste(files_grp1, collapse = ",")), 
    		"-n2", group2_name, "-c2", shQuote(paste(files_grp2, collapse = ",")),
    		"-o", raw_methylasso_output_dir, 
    		"-s", "TRUE" #Skip LMR, UMR, DMV and PMD identification to focus on DMRs
    		#, "-f", "FALSE" #can choose to skip pdf figure generation but i think it's cute to look at them during the dev phase 
    		))

#Outputs `treatment_vs_control_dmrs.tsv` and a bunch of pdf files in output directory

#EXTRA POSTPROCESSING TO GET TO ONE FORMAT REGARDLESS OF METHOD 
#Plus conversion to .bed format expected by the master yaml 

DMR_file <- file.path(raw_methylasso_output_dir, paste0(group1_name, "_vs_", group2_name, "_dmrs.tsv"))
if (!file.exists(DMR_file)) {stop("MethyLasso output file not found: ", DMR_file)}

source("postprocess_methylasso.R")

postprocess_methylasso(
    input_file = DMR_file,
    output_file = output_file_path
)

unlink(input_dir, recursive = TRUE)

