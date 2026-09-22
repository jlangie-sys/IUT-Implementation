## This is a shell script that calls METAL to meta-analyze multiple studies. 

##Information  on how to set up command line flags in shell was obtained from (https://linuxconfig.org/bash-script-flags-usage-with-arguments-examples and https://medium.com/@wujido20/handling-flags-in-bash-scripts-4b06b4d0ed04) 

##If your column names contain special characters, you may have to put them in quotations marks to run the script. For example, if your standard error column name is LOG(OR)_SE, you will likely have to write 'LOG(OR)_SE'. 


# set up options


while getopts 's:m:r:a:p:d:b:w:f:n:o:he' OPTION; do # the colon ":" indicates that the flag takes an argument
  case "$OPTION" in 
   s)
     scheme=$OPTARG
     ;;
   m) 
     marker_id=$OPTARG
     ;;
   r)
     ref=$OPTARG
     ;;
   a)
     alt=$OPTARG
     ;;
   p)
     pvalue=$OPTARG
     ;;
   d)
     delimiter=$OPTARG
     ;;
   b)
     beta=$OPTARG
     ;;
   w)
     weight=$OPTARG
     ;;
   f)
     files+=("$OPTARG") #takes a list of files
     ;;
   o)
     outfile=$OPTARG
     ;;
   h)
     echo '     
script usage: script.sh [-s scheme ] [-m marker_id] [-r ref] [-a alt] [-p pvalue] [-d delimiter] [-b beta] [-w weight] [-f files] [-o outfile] [-h] [-e]
 
Options 		Description
-s			SCHEME, either STDERR for inverse variance or SAMPLESIZE for sample size weighted analysis
-m			MARKER, marker ID column
-r			ALLELE, reference allele column
-a			ALLELE, alternative allele column
-p			PVALUE, p-value column
-d			SEPARATOR, either WHITESPACE, COMMA, or TAB
-b			EFFECT, if effect is in odds ratio scale, write log(effect column)
-w			Weight label, either standard deviation or sample size column
-f			Files, place in quotation marks (eg "file1.txt file2.txt")
-o			Output file prefix
-e			Example
-h			Help!'
     ;;
   e)
    echo 'bash METAL_auto.sh -s STDERR -m ID -r REF -a ALT -b beta -p PVALUE -d TAB -w SE  -f "file1.txt file2.txt file3.txt" -o meta_analysis_test '
     ;;
  esac
done

#set up "if, then" statement for different meta-analysis schemes (STDERR vs SAMPLESIZE)

if [ "$scheme" == "STDERR" ]; then #you need to leave spaces between variable and bracket !!


  printf -- "SCHEME $scheme" > METAL_script_"$outfile".txt
  
  for i in ${files[@]}; do # ${files[@]} loops through the list 
  
   printf -- "\n\n# new study\nMARKER $marker_id\nALLELE $ref $alt \nEFFECT $beta\nPVALUE $pvalue\nSTDERR $weight\nPROCESS $i \n\n%.0s"
   done >> METAL_script_"$outfile".txt # the double arrows ">>" appends the output to the file
  
  printf 'OUTFILE '$outfile' .txt \nANALYZE\n\nQUIT\n' >> METAL_script_"$outfile".txt

  /project/chia657_28/programs/generic-metal/metal METAL_script_"$outfile".txt

elif [ "$scheme" == "SAMPLESIZE" ]; then  

   printf -- "SCHEME $scheme" > METAL_script_"$outfile".txt

   for i in ${files[@]}; do # ${files[@]} loops through the list 

    printf -- "\n\n# new study\nMARKER $marker_id\nALLELE $ref $alt \nEFFECT $beta\nPVALUE $pvalue\nSCHEME $scheme \nWEIGHTLABEL $weight\nPROCESS $i \n\n%.0s"
    done >> METAL_script_"$outfile".txt # the double arrows ">>" appends the output to the file
   
   printf 'OUTFILE '$outfile'.txt \nANALYZE\n\nQUIT\n' >> METAL_script_"$outfile".txt

   /project/chia657_28/programs/generic-metal/metal METAL_script_"$outfile".txt


fi 


#run METAL, change path to metal if necessary

#/project/chia657_28/programs/generic-metal/metal METAL_script.txt

