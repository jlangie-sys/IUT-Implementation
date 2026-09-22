# IUT-Implementation
This is a workflow to perform the ancestry-genotype intersection of union test (IUT) from Shriner et al., (2023). In this implementation, it is only applicable to three way admixed populations. 

Citation: Shriner, D., Bentley, A. R., Gouveia, M. H., Heuston, E. F., Doumatey, A. P., Chen, G., ... & Rotimi, C. N. (2023). Universal genome-wide association studies: Powerful joint ancestry and association testing. Human Genetics and Genomics Advances, 4(4).


# Perform local ancestry inference

Call local ancestry using RFMIX (https://github.com/slowkoni/rfmix) and a suitable reference panel.

Citation: Maples, B. K., Gravel, S., Kenny, E. E., & Bustamante, C. D. (2013). RFMix: a discriminative modeling approach for rapid and robust local-ancestry inference. The American Journal of Human Genetics, 93(2), 278-288.

# Perform admixture mapping 

Import RFMIX local ancestry posterior probabilities as PLINK dosages using LAMisc package (https://github.com/tszfungc/LAmisc) from Tsz Fung Chan. Use PLINK to perform association testing. 


# Run Tractor (https://github.com/Atkinson-Lab/Tractor)

Citation: Atkinson, E. G., Maihofer, A. X., Kanai, M., Martin, A. R., Karczewski, K. J., Santoro, M. L., ... & Neale, B. M. (2021). Tractor uses local ancestry to enable the inclusion of admixed individuals in GWAS and to boost power. Nature genetics, 53(2), 195-204.


# Step 2: Use ancestry-specific VCF files to generate VCF files stratified by copies of your index ancestry (e.g. 0 copies of Indigenous American ancestry, 1 copy of IA, 2 copies of IA)

Run fileprep.sh. This script calls file_prep_IUT.py to format VCF files for use in local-ancestry stratified association testing and outputs vcf files with the following suffixes: ".zero.cp.vcf",".one.cp.vcf",".two.cp.vcf." Tractor ancestry specific vcf files are used an input. Run " bash fileprep.sh -h" for help. 

# Step 3: Perform local-ancestry stratified association testing

Run la_strat_assoc_fin.sh. This script calls plink2 to perform local ancestry stratified association testing in each of the outputted VCF files. It takes vcf files, a pheno file (PLINK format), covariate file (PLINK format), trait name, effect column name, and PLINK extension name as input. Run "bash la_strat_assoc_fin.sh -h" for help. 

# Step 4: Execute IUT test



