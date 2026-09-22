#usage: python3 merge_impr_edits.py "other_anc1.vcf,other_anc2.vcf" "outfile.vcf"
#example: python3 merge_impr_edits.py "afr_anc_test.vcf,eur_anc_test.vcf" "afr_eur_merged_test.vcf"


import pandas as pd
import gzip
import sys
import pysam


##load in ancestry specific vcf files, use tab and pipe ("|") delimiters

list_of_names = sys.argv[1]

items = list_of_names.split(",")

quoted_items = [f"{item}" for item in items]
result = ",".join(quoted_items)


list_of_names = items

dataframes_list = []

for i in range(len(list_of_names)):
	temp_df = pd.read_csv(list_of_names[i],sep = "[\t,|]", engine = "python", comment = "#", header = None, na_values = ".")
	dataframes_list.append(temp_df)




##combine multiple datasets using list and loop

vcfs = dataframes_list

#vcf_final = vcfs[0] 

vcf_final = dataframes_list[0] #first in the list

#loop



for vcf in dataframes_list[1:]:
	vcf_final = vcf_final.combine_first(vcf)


#tranform all genotypes to integers (get rid of decimals)

vcf_final[vcf_final.columns[9:len(vcf_final.columns)]] = vcf_final[vcf_final.columns[9:len(vcf_final.columns)]].fillna(9) # fill in missings with a 9

#vcf_final[vcf_final.columns[5]] = vcf_final[vcf_final.columns[5]].fillna('.') # add period to QUAL column

vcf_final[vcf_final.columns[9:len(vcf_final.columns)]] = vcf_final[vcf_final.columns[9:len(vcf_final.columns)]].astype(int) # convert to integer to get rid of decime

vcf_final[vcf_final.columns[9:len(vcf_final.columns)]] = vcf_final[vcf_final.columns[9:len(vcf_final.columns)]].replace(9,'.')


# merge genotypes back together
#vcf_final["new"] = vcf_final.iloc[:,9].astype(str) + '|' + vcf_final.iloc[:,10].astype(str)

for i in range(0,len(vcf_final.columns) - 9, 2): # minus 9 for the first 9 information columns
	vcf_final["new"+"_"+str(i)] = vcf_final.iloc[:,9 + i].astype(str) + '|' + vcf_final.iloc[:,10 + i].astype(str)

#remove all rows without "new" string
vcf_final = vcf_final.filter(regex="new")

#get info
info = vcfs[0].iloc[:,0:9]

#merge info and genotypes

vcf_info = pd.concat([info, vcf_final], axis=1)
print(vcf_info)

#get header 

vcf_h = pysam.VariantFile(list_of_names[0])
header = vcf_h.header


#write new vcf file with header as comment

with open(sys.argv[2], 'w') as f:
	f.write(str(header))
	vcf_info.to_csv(f, index=False,sep = '\t', header = False,na_rep='.' )

