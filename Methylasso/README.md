# DMR_benchmark_methylasso_analysis_module

Note from Zuzka: in the bash script, there is an absolute path to reference the MethyLasso.R script, this might need to be changed. Also possible to run directly from the MethyLasso.R script

# Installation
```bash
conda env create -f methylasso-main/conda_env.yml
conda activate MethyLasso
R CMD INSTALL --preclean methylasso-main
```

# Running analysis script via bash:

```bash
bash run_methylasso.sh  <input_directory> <output_directory>
``` 

# Running analysis via R:
```bash
Rscript MethyLasso.R --n1 <group1> --c1 <condition1_replicate1,condition1_replicate2,..> --n2 <group2> --c2 <condition2_replicate1,condition2_replicate2,..>
```
Hint: `--c1 <....>` can be referenced by `$(ls "$indir"/noh_sorted_control_sample*tsv | tr '\n' ',' | sed 's/,$//')`

# Output files:
Outputs `treatment_vs_control_dmrs.tsv` and a bunch of pdf files in output directory.
specify output directory via -o argument 

`treatment_vs_control_dmrs.tsv` contains DMR analysis results.

Two histograms are generated for each replicate in each condition in a pdf file name_replicate_plots.pdf containing: a distribution of the sequencing depth and distribution of the methylation of CpGs obtained after applying the minimum coverage per CpG (option -m).

For the LMR/UMR/DMV/PMD part, two tab-delimited files will be generated for each condition name_lmr_umr_dmv.tsv and name_pmd.tsv containing: chr / start / end / number of CpGs / methylation / standard deviation / category

After PMDs identification, a smooth scatter plot containing the standart deviation and mean methylation of each PMDs is generated in a pdf file for each condition name1_pmds_plot.pdf and name2_pmds_plot.pdf.


For the DMR part, one tab-delimited file will be generated name1_vs_name2_dmrs.tsv containing: chr / start / end / number of CpGs condition 1 / number of CpGs condition 2 / replicate coverage score / mean methylation 1 / mean methylation 2 / methylation difference / p-value / q-value / annotation If the first part is not run (option -s), the last annotation column will not be added.

After DMRs identification, a smooth scatter plot containing the mean methylation 1 and mean methylation 2 of each DMRs is generated in a pdf file name1_vs_name2_dmrs_plot.pdf.
