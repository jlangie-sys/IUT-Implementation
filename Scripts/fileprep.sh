module load gcc/13.3.0 python/3.9.21 >/dev/null 2>&1

while getopts 'i:n:o:h' OPTION; do
  case "$OPTION" in 
   i)
     index=$OPTARG
     ;;
   n)
     nonindex=$OPTARG
     ;;
   o)
     outfile=$OPTARG
     ;;
   h)
     echo '
This script prepares Tractor ancestry specific VCF files for usage in the IUT pipeline. The outputs are VCF files containing genotype information for individuals with 0, 1, and 2 copies of your ancestry component of interest (index ancestry). These files will be used for local ancestry stratified association testing.

script usage: script.sh [-i index.vcf] [-n nonindex.vcf] [-o outfile_prefix] [-h]

Options:		Description:
-i			Index Ancestry VCF file, output from Tractor ancestry deconvolution step (e.g "chr1.dose.anc1.vcf")
-n			List of Non Index Ancestry VCF files, output from Tractor ancestry deconvolution step (e.g "chr1.dose.anc0.vcf,chr1.dose.anc2.vcf")
-o			Outfile prefix (do not write file extension)
-h			Help!'
     ;;
  esac
done

if [ -n "$index" ]; then #runs script only if index vcf is supplied
 
##Create 0 copies of index ancestry file

python file_prep_IUT.py $nonindex  "$outfile".merged_other.vcf # merges non index ancestry vcf files and outputs merged file (merged_other.vcf)

#remove all half calls from merge_other.vcf to exclude mark as missing individuals who has one copy of the index ancestry

sed 's/1|\./\.\|./g' "$outfile".merged_other.vcf | sed 's/\.|1/\.\|\./g' |  sed 's/0|\./\.\|./g'| sed 's/\.|0/\.\|\./g'   > "$outfile".zero.cp.vcf # 0 copies of index ancestry file

## Create 1 copy of index ancestry file

# set all full calls as missing in non index ancestry merged file and index ancestry file

sed  's/0|1/\.|./g' "$outfile".merged_other.vcf |  sed  's/1|0/\.|./g' | sed  's/0|0/\.|./g' | sed  's/1|1/\.|./g'  > "$outfile".non_index_no_full.vcf

sed 's/0|1/\.|./g' $index |  sed  's/1|0/\.|./g' | sed  's/0|0/\.|./g' | sed  's/1|1/\.|./g' > "$outfile".index_no_full.vcf


python file_prep_IUT.py ""$outfile".non_index_no_full.vcf,"$outfile".index_no_full.vcf" "$outfile".one.cp.vcf # 1 copy of index ancestry file

## Create 2 copies of index ancestry file

# set all half calls as missing

sed 's/1|\./\.\|./g' $index | sed 's/\.|1/\.\|\./g' |  sed 's/0|\./\.\|./g'| sed 's/\.|0/\.\|\./g'  > "$outfile".two.cp.vcf # 2 copies of index ancestry file 

#remove intermediate files

#rm *full.vcf merged_other.vcf

fi


