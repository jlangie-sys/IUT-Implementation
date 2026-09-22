#!/usr/bin/env Rscript
#Usage: 'admixture_mapping_sumstat_chr'${SLURM_ARRAY_TASK_ID}'.txt' Z_STAT P 'LA_strat_meta_analyzed_chr'${SLURM_ARRAY_TASK_ID}'_1.txt' 'zero_cp_amr_chr'${SLURM_ARRAY_TASK_ID}'_edit.afreq' 'two_cp_amr_chr'${SLURM_ARRAY_TASK_ID}'_edit.afreq' 'IUT_sumstats_chr'${SLURM_ARRAY_TASK_ID}'.txt'

args <- commandArgs(trailingOnly = TRUE)

library(data.table)
library(tidyr)
library(dplyr)
library(RMediation)


AM = fread(args[1], header = TRUE)
AM = rename(AM, Z_AM = args[2])
AM = rename(AM, P_AM = args[3])
AM = rename(AM, ID_AM = ID)

Meta = fread(args[4], header = TRUE)
print(head(Meta))
Meta = rename(Meta, P_Meta = 'P-value')
#Meta = rename(Meta, CHROM_Meta = '#CHROM')
#Meta = rename(Meta, POS_Meta = POS)



##freq0 = fread(args[5], header = TRUE)
#freq0 = rename(freq0, REF_freqfile = REF)
#freq0 = rename(freq0, ALT_freqfile = ALT)
##freq0 = rename(freq0, CHROM = '#CHROM')
##freq0 = rename(freq0, ALT1_FREQ0 = ALT1_FREQ)
##print(head(freq0))

##freq2 = fread(args[6], header = TRUE)
#freq2 = rename(freq2, REF_freqfile = REF)
#freq2 = rename(freq2, ALT_freqfile = ALT)
##freq2 = rename(freq2, CHROM = '#CHROM')
##freq2 = rename(freq2, ALT1_FREQ2 = ALT1_FREQ)
##print(head(freq2))

##Adjust meta file

Meta$ID_TRUE = Meta$MarkerName

Meta = separate_wider_delim(Meta, cols = MarkerName, delim = ":", names = c("CHROM_Meta", "POS_Meta","REF","ALT"))
#Meta = rename(Meta, CHROM_Meta = '#CHROM')
#Meta = rename(Meta, POS_Meta = POS)

Meta$POS_Meta = as.integer(Meta$POS_Meta)

#Meta = rename(Meta, P_Meta = 'P-value')

#drop VCF REF and ALT
#Meta = subset(Meta, select = -c(REF_VCF, ALT_VCF))

# Calculate Z_Meta

Meta$P_Meta = as.numeric(Meta$P_Meta)

Meta$Z_Meta = qnorm(Meta$P_Meta/2, lower.tail = FALSE) * sign(Meta$Effect)
 

##Adjust freq files

#place allele freqs in right direction

#freq0$ALT_Freq0_True = NA

#freq0$ALT_Freq0_True[freq0$ALT == toupper(Meta$Allele2) & freq0$REF == toupper(Meta$Allele1) ] = freq0$ALT1_FREQ[freq0$ALT == toupper(Meta$Allele2) & freq0$REF == toupper(Meta$Allele1) ]

#print(str(freq0$ALT1_FREQ[freq0$ALT == toupper(Meta$Allele2)]))


#freq0[freq0$ALT == toupper(Meta$Allele2)]$ALT_Freq0_True = freq0[freq0$ALT == toupper(Meta$Allele2)]$ALT1_FREQ

#freq0$ALT_Freq0_True[freq0$REF == toupper(Meta$Allele2) & freq0$ALT == toupper(Meta$Allele1] = 1 - freq0$ALT1_FREQ[freq0$REF == toupper(Meta$Allele2)  & freq0$ALT == toupper(Meta$Allele1]


#print(head(freq0))

#freq0[freq0$REF == toupper(Meta$Allele2)]$ALT_Freq0_True = 1 - freq0[freq0$REF == toupper(Meta$Allele2)]$ALT1_FREQ

#freq local anc strat 2

#freq2$ALT_Freq2_True = NA

#freq2$ALT_Freq2_True[freq2$ALT == toupper(Meta$Allele2)] = freq2$ALT1_FREQ[freq2$ALT == toupper(Meta$Allele2)]


#freq2[freq2$ALT == toupper(Meta$Allele2)]$ALT_Freq2_True = freq2[freq2$ALT == toupper(Meta$Allele2)]$ALT1_FREQ

#freq2$ALT_Freq2_True[freq2$REF == toupper(Meta$Allele2)] = 1 - freq2$ALT1_FREQ[freq2$REF == toupper(Meta$Allele2)]

#print(head(freq2))
#freq2[freq2$REF == toupper(Meta$Allele2)] = 1 - freq2[freq2$REF == toupper(Meta$Allele2)]$ALT1_FREQ
#Merge all dataframes by nearest position

#set all as data tables

Meta = as.data.table(Meta)

#setkey(AM,POS)
#setkey(Meta,POS)
#setkey(freq0,POS)
#setkey(freq2,POS)


#print(head(freq0))

#print(head(freq2))

#freqs = freq0[freq2,roll = "nearest"]
##freqs = merge(freq0,freq2, by =c("ID","CHROM","POS","REF","ALT"))
##freqs_sort = freqs[order(freqs$POS),]
Meta_sort = Meta[order(Meta$POS_Meta),]
Meta_sort = rename(Meta_sort, ID = ID_TRUE)

#Meta_freqs = cbind(Meta_sort,freqs_sort)
##Meta_freqs = merge(Meta_sort,freqs_sort, by = c("ID","ALT","REF"))

#flip around alleles

#Meta_freqs$ALT_Freq0_True <- ifelse(Meta_freqs$Allele1 == Meta_freqs$REF_freqfile & Meta_freqs$Allele2 == Meta_freqs$ALT_freqfile , Meta_freqs$ALT_Freq0, Meta_freqs$ALT_Freq0_True)

##Meta_freqs$ALT_Freq0_True[Meta_freqs$ALT == toupper(Meta_freqs$Allele2) & Meta_freqs$REF == toupper(Meta_freqs$Allele1) ] = Meta_freqs$ALT1_FREQ0[ Meta_freqs$ALT == toupper(Meta_freqs$Allele2) & Meta_freqs$REF == toupper(Meta_freqs$Allele1)]

##Meta_freqs$ALT_Freq0_True[ Meta_freqs$REF == toupper(Meta_freqs$Allele2) & Meta_freqs$ALT == toupper(Meta_freqs$Allele1) ] = 1 -  Meta_freqs$ALT1_FREQ0[ Meta_freqs$REF == toupper(Meta_freqs$Allele2) & Meta_freqs$ALT == toupper(Meta_freqs$Allele1)]


##Meta_freqs$ALT_Freq2_True[ Meta_freqs$ALT == toupper(Meta_freqs$Allele2) & Meta_freqs$REF == toupper(Meta_freqs$Allele1) ] = Meta_freqs$ALT1_FREQ2[ Meta_freqs$ALT == toupper(Meta_freqs$Allele2) & Meta_freqs$REF == toupper(Meta_freqs$Allele1)]

##Meta_freqs$ALT_Freq2_True[ Meta_freqs$REF == toupper(Meta_freqs$Allele2) & Meta_freqs$ALT == toupper(Meta_freqs$Allele1) ] = 1 -  Meta_freqs$ALT1_FREQ2[ Meta_freqs$REF == toupper(Meta_freqs$Allele2) & Meta_freqs$ALT == toupper(Meta_freqs$Allele1)]




#print(head(freqs))

#freqs$ID_freq <- paste0(freqs$CHROM,":", freqs$POS,":",freqs$REF,":",freqs$ALT)

setkey(Meta_sort,POS)
setkey(AM,POS)

AM_Meta_freqs = AM[Meta_sort,roll = "nearest"]
#print(head(AM_Meta))
#AM_Meta = rename(AM_Meta, CHROM = '#CHROM')
#AM_Meta = rename(AM_Meta, CHROM = '#CHROM')
#AM_Meta[AM_Meta$Allele1 == tolower(freqs$REF),]$REF_Match = freqs[freqs$REF == toupper(AM_Meta$Allele1) ,]$REF

#AM_Meta[AM_Meta$Allele1 == tolower(freqs$REF) & AM_Meta$Allele2 == tolower(freqs$ALT),]$REF_Match = freqs[AM_Meta$Allele1 == tolower(freqs$REF) & AM_Meta$Allele2 == tolower(freqs$ALT),]$REF


#AM_Meta[AM_Meta$Allele2 == tolower(freqs$REF) & AM_Meta$Allele1 == tolower(freqs$ALT),]$REF_Match = freqs[AM_Meta$Allele2 == tolower(freqs$REF) & AM_Meta$Allele1 == tolower(freqs$ALT),]$REF


# AM_Meta$ALT_Match[AM_Meta$Allele1 == tolower(freqs$REF) & AM_Meta$Allele2 == tolower(freqs$ALT)] <- freqs$ALT[AM_Meta$Allele1 == tolower(freqs$REF) & AM_Meta$Allele2 == tolower(freqs$ALT)]

#AM_Meta$ALT_Match[AM_Meta$Allele2 == tolower(freqs$REF) & AM_Meta$Allele1 == tolower(freqs$ALT)] <- freqs$ALT[AM_Meta$Allele2 == tolower(freqs$REF) & AM_Meta$Allele1 == tolower(freqs$ALT)]


#AM_Meta$ID_TRUE <- paste0(AM_Meta$CHROM,":", AM_Meta$POS,":",AM_Meta$REF,":",AM_Meta$ALT)

#setkey(AM_Meta, POS)
#setkey(freqs,POS)


#AM_Meta_freqs = AM_Meta[freqs,roll = "nearest"]

#freq_sort = freqs[order(freqs$POS, decreasing = FALSE),] 
#freq_sorted_only = subset(freq_sort, select = c(ALT_Freq0_True,ALT_Freq2_True,ID_freq))
#AM_Meta_sort = AM_Meta[order(AM_Meta$POS, decreasing = FALSE),] 

#AM_Meta_freqs = merge(AM_Meta,freqs, by = "ID_TRUE)
#AM_Meta_freqs = cbind(AM_Meta_sort,freq_sorted_only)

#print(head(AM_Meta_freqs))


#clean up merged dataset
#AM_Meta_freqs = rename(AM_Meta_freqs, CHROM = '#CHROM')
#AM_Meta_freqs = rename(AM_Meta_freqs, P_Meta = 'P-value')
#AM_Meta_freqs = rename(AM_Meta_freqs, Z_AM = args[2])
#AM_Meta_freqs = rename(AM_Meta_freqs, P_AM = args[3])

AM_Meta_freqs = subset(AM_Meta_freqs, select = c(CHROM,POS, OBS_CT,Z_AM,P_AM,Allele1,Allele2,Effect,StdErr,P_Meta,Z_Meta))

##Calculate Z statistic 
#control for inflation

lambda = as.numeric(args[8])

AM_Meta_freqs$Z_Meta_gc = sqrt(AM_Meta_freqs$Z_Meta^2/lambda)

AM_Meta_freqs$Z_IUT = AM_Meta_freqs$Z_Meta*AM_Meta_freqs$Z_AM

AM_Meta_freqs$Z_IUT_gc = AM_Meta_freqs$Z_Meta_gc*AM_Meta_freqs$Z_AM

##Calculate P value

#AM_Meta_freqs$P_IUT[AM_Meta_freqs$Z_IUT > 0] = pnorm(AM_Meta_freqs$Z_IUT, lower.tail = FALSE)
#AM_Meta_freqs[AM_Meta_freqs$Z_IUT > 0]$P_IUT = pnorm(AM_Meta_freqs[AM_Meta_freqs$Z_IUT > 0]$Z_IUT, lower.tail = FALSE)

#AM_Meta_freqs$P_IUT[AM_Meta_freqs$Z_IUT > 0 & !is.na(AM_Meta_freqs$Z_IUT)] = pnorm(AM_Meta_freqs$Z_IUT[AM_Meta_freqs$Z_IUT > 0 & !is.na(AM_Meta_freqs$Z_IUT)], lower.tail = FALSE)

#AM_Meta_freqs$P_IUT[AM_Meta_freqs$Z_IUT > 0 & !is.na(AM_Meta_freqs$Z_IUT)] = pprodnormal(AM_Meta_freqs$Z_IUT[AM_Meta_freqs$Z_IUT > 0 & !is.na(AM_Meta_freqs$Z_IUT)], mu.x = 0, mu.y = 0, se.x = 1, se.y = 1, lower.tail = FALSE)


#AM_Meta_freqs$P_IUT[AM_Meta_freqs$Z_IUT < 0] = pnorm(AM_Meta_freqs$Z_IUT, lower.tail = TRUE)
# AM_Meta_freqs[AM_Meta_freqs$Z_IUT < 0]$P_IUT = pnorm(AM_Meta_freqs[AM_Meta_freqs$Z_IUT < 0]$Z_IUT, lower.tail = TRUE)
#AM_Meta_freqs$P_IUT[AM_Meta_freqs$Z_IUT < 0 & !is.na(AM_Meta_freqs$Z_IUT)] = pnorm(AM_Meta_freqs$Z_IUT[AM_Meta_freqs$Z_IUT < 0 & !is.na(AM_Meta_freqs$Z_IUT)], lower.tail = FALSE)

#AM_Meta_freqs$P_IUT[AM_Meta_freqs$Z_IUT < 0 & !is.na(AM_Meta_freqs$Z_IUT)] = pprodnormal(AM_Meta_freqs$Z_IUT[AM_Meta_freqs$Z_IUT < 0 & !is.na(AM_Meta_freqs$Z_IUT)], mu.x = 0, mu.y = 0, se.x = 1, se.y = 1, lower.tail = TRUE)

 AM_Meta_freqs$P_IUT[!is.na(AM_Meta_freqs$Z_IUT)]  =  sapply(abs(AM_Meta_freqs$Z_IUT[!is.na(AM_Meta_freqs$Z_IUT)]),function(z)  pprodnormal(z, mu.x = 0, mu.y = 0, se.x = 1, se.y = 1, lower.tail = FALSE)$p)

#calc GC IUT p-value

 AM_Meta_freqs$P_IUT_gc[!is.na(AM_Meta_freqs$Z_IUT_gc)]  =  sapply(abs(AM_Meta_freqs$Z_IUT_gc[!is.na(AM_Meta_freqs$Z_IUT_gc)]),function(z)  pprodnormal(z, mu.x = 0, mu.y = 0, se.x = 1, se.y = 1, lower.tail = FALSE)$p)


write.table(AM_Meta_freqs, args[7], quote = FALSE, col.names = TRUE, row.names = FALSE, sep = '\t')

