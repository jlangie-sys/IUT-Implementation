
while getopts 'f:p:c:t:b:e:h' OPTION; do
  case "$OPTION" in
   f)
     file=$OPTARG
     ;;
   p)
     pheno=$OPTARG
     ;;
   c)
     covar=$OPTARG
     ;;
   t)
     trait=$OPTARG
     ;;
   b)
     beta=$OPTARG
     ;;
   e)
     extension=$OPTARG
     ;;
   h)
    echo '

This script performs local ancestry stratified association testing using plink v.2. (Chang et al., 2015) and meta-analyses the regression output using a inverse variance weighted method in METAL (Willer et al., 2010). Because the regression output is from plink, it assumes specific names for the columns (e.g. "ID" for marker ID).

script usage: bash script.sh [-f file_prefix] [-p pheno_file] [-c covar_file] [-t pheno_name] [-b beta_column] [-e extension][-h]

Options			Description
-f			File prefix, do not include extension (e.g do not include "zero.cp.vcf")
-p			Phenotype file, use plink format
-c			Covariate file, use plink format
-t			Trait or phenotype name as written in phenotype file
-b			Name of effect column, if effect is in odds ratio scale, write log(effect_column_name)
-e			Extension of summary statistic file outputted by plink (eg ".glm.logistic.hybrid")
-h			Help!'
    ;;
  esac
done


if [ -n "$file" ] ; then

#local ancestry stratified regression

plink2 --vcf "$file".zero.cp.vcf --glm --pheno $pheno  --covar $covar --out "$file".zero.cp --vif 10000 --covar-name PC1 PC2 PC3 PC4 PC5 PC6 PC7 PC8 PC9 PC10 PC11 PC12 PC13 PC14 PC15 PC16 PC17 PC18 PC19 PC20 sex 

plink2 --vcf "$file".one.cp.vcf --glm --pheno $pheno  --covar $covar --out "$file".one.cp --vif 10000 --covar-name PC1 PC2 PC3 PC4 PC5 PC6 PC7 PC8 PC9 PC10 PC11 PC12 PC13 PC14 PC15 PC16 PC17 PC18 PC19 PC20 sex

plink2 --vcf "$file".two.cp.vcf --glm --pheno $pheno   --covar $covar --out "$file".two.cp  --vif 10000 --covar-name PC1 PC2 PC3 PC4 PC5 PC6 PC7 PC8 PC9 PC10 PC11 PC12 PC13 PC14 PC15 PC16 PC17 PC18 PC19 PC20 sex 

#restrict to genotype effects and non-NAs

sed '1p;/ADD/!d' "$file".zero.cp."$trait"."$extension" | grep -v "UNFINISHED" > "$file".zero.cp.sumstats.txt

sed '1p;/ADD/!d' "$file".one.cp."$trait"."$extension" | grep -v "UNFINISHED" > "$file".one.cp.sumstats.txt

sed '1p;/ADD/!d' "$file".two.cp."$trait"."$extension" | grep -v "UNFINISHED" > "$file".two.cp.sumstats.txt

#Meta analyze with script that calls METAL

bash METAL_auto.sh -s STDERR -m ID -r OMITTED -a A1 -p P -d TAB -b $beta -w 'LOG(OR)_SE' -f ""$file".zero.cp.sumstats.txt "$file".one.cp.sumstats.txt "$file".two.cp.sumstats.txt" -o "$file".geno.condition.la.sumstat 

#get allele frequencies

plink2 --vcf "$file".zero.cp.vcf --freq 'cols='pos,chrom,ref,alt,alt1freq  --out "$file"_zero_cp

plink2 --vcf "$file".one.cp.vcf  --freq 'cols='pos,chrom,ref,alt,alt1freq  --out "$file"_one_cp

plink2 --vcf "$file".two.cp.vcf --freq 'cols='pos,chrom,ref,alt,alt1freq  --out "$file"_two_cp

sed 's/ALT_FREQS/zero_cp_ALT_FREQS/g' "$file"_zero_cp.afreq > "$file"_zero_cp_edit.afreq

sed 's/ALT_FREQS/zero_cp_ALT_FREQS/g' "$file"_two_cp.afreq > "$file"_two_cp_edit.afreq


fi
