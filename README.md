# IUT-Implementation
This is a workflow to perform the ancestry-genotype intersection of union test (IUT) from Shriner et al., (2023). In this implementation, it is only applicable to three way admixed populations. 


# Step i: Perform local ancestry inference (Pre-Step)

Call local ancestry using RFMIX (Maples et al., 2013; https://github.com/slowkoni/rfmix) and a suitable reference panel.


# Step ii: Perform admixture mapping (Pre-Step)

Import RFMIX local ancestry posterior probabilities as PLINK v.2 (Chang et al., 2015) dosages using LAMisc package (https://github.com/tszfungc/LAmisc) from Tsz Fung Chan. Use PLINK v.2  to perform association testing. 


# Step iii: Obtain ancestry specific VCF files using Tractor (Pre-Step)

Run scripts from Tractor repository (Atkinson et al., 2021; https://github.com/Atkinson-Lab/Tractor).


# Step 1: Use ancestry-specific VCF files to generate VCF files stratified by copies of your index ancestry (e.g. 0 copies of Indigenous American ancestry, 1 copy of IA, 2 copies of IA)

Run fileprep.sh. This script calls file_prep_IUT.py to format VCF files for use in local-ancestry stratified association testing and outputs vcf files with the following suffixes: ".zero.cp.vcf",".one.cp.vcf",".two.cp.vcf." Tractor ancestry specific vcf files are used an input. Run " bash fileprep.sh -h" for help. 

# Step 2: Perform local-ancestry adjusted association testing

Run la_strat_assoc_fin.sh. This script calls PLINK v.2 (Chang et al., 2015) to perform local ancestry stratified association testing in each of the outputted VCF files and meta-analyzes the results using METAL (Willer et al., 2010). It takes vcf files, a pheno file (PLINK format), covariate file (PLINK format), trait name, effect column name, and PLINK extension name as input. The script will output meta-analyzed summary statistics (".geno.condition.la.sumstat.txt") and per strata allele frequency files ("zero_cp_amr_edit.afreq","one_cp_amr_edit.afreq", "two_cp_amr_edit.afreq"). Run "bash la_strat_assoc_fin.sh -h" for help. 



# Step 3: Perform IUT 

Run IUT_fin.R. Usage can be found in the first line of the R script. It takes as input admixture mapping summary statistics, AM summary statistic column names (Z-score,P-value), local ancestry adjusted genotype association summary statistics (from la_strat_assoc_fin.sh), and per strata allele frequencies (also from la_strat_assoc_fin.sh). 

# Citations

Atkinson, E. G., Maihofer, A. X., Kanai, M., Martin, A. R., Karczewski, K. J., Santoro, M. L., ... & Neale, B. M. (2021). Tractor uses local ancestry to enable the inclusion of admixed individuals in GWAS and to boost power. Nature genetics, 53(2), 195-204.

Chang, C. C., Chow, C. C., Tellier, L. C., Vattikuti, S., Purcell, S. M., & Lee, J. J. (2015). Second-generation PLINK: rising to the challenge of larger and richer datasets. Gigascience, 4(1), s13742-015

Maples, B. K., Gravel, S., Kenny, E. E., & Bustamante, C. D. (2013). RFMix: a discriminative modeling approach for rapid and robust local-ancestry inference. The American Journal of Human Genetics, 93(2), 278-288.

Shriner, D., Bentley, A. R., Gouveia, M. H., Heuston, E. F., Doumatey, A. P., Chen, G., ... & Rotimi, C. N. (2023). Universal genome-wide association studies: Powerful joint ancestry and association testing. Human Genetics and Genomics Advances, 4(4).

Willer, C. J., Li, Y., & Abecasis, G. R. (2010). METAL: fast and efficient meta-analysis of genomewide association scans. Bioinformatics, 26(17), 2190-2191. 




