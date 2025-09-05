import yaml 
import os
with open('effscreen.config') as conf:
    config=yaml.safe_load(conf)
import glob
fw=glob.glob('*_1.fastq.gz')
samps=[os.path.basename(f).replace('_1.fastq.gz','') for f in fw]
rule all:
    input:
        expand('{samp}_aln_Aligned.sortedByCoord.out.bam',samp=samps)
rule trim:
    input:
        fw=['{samp}_1.fastq.gz'],
        rv=['{samp}_2.fastq.gz'],
    output:
        trimmedfw='{samp}_trimmed.1.fastq.gz',
        trimmedrv='{samp}_trimmed.2.fastq.gz'
    threads: 4
    params:
        cutadaptpath=config['cutadapt_path'],
        adapta=config['adapter1'],
        adaptA=config['adapter2']
    shell:
        '''
        {params.cutadaptpath} cutadapt -a {params.adapta} -A {params.adaptA} -o {output.trimmedfw} -p {output.trimmedrv} {input.fw} {input.rv}
        '''
rule idx:
    input:
        ref=config['REF'],
        gtf=config['GTF']
    output:
        idxdir=config['IDX_DIR']
    threads:
        18
    shell:
        '''
        module load star
        mkdir {output} && STAR --runThreadN {threads} --runMode genomeGenerate --genomeDir {output} --genomeFastaFiles {input.ref} --sjdbGTFfile {input.gtf} --sjdbOverhang 100
        '''
rule aln:
    input:
        fw='{samp}_trimmed.1.fastq.gz',
        rv='{samp}_trimmed.2.fastq.gz',
        idxdir=config['IDX_DIR']
    params:
        alnpref='{samp}_aln_',
        outbam='{samp}.bam'
    output:
        '{samp}_aln_Aligned.sortedByCoord.out.bam'
    params:
        alnpref='{samp}_aln'
    threads:
        12
    shell:
        '''
        STAR --genomeDir {input.idxdir} --readFilesCommand zcat --readFilesIn {input.fw} {input.rv} --outFileNamePrefix {params.alnpref} --runThreadN {threads} --outSAMtype BAM SortedByCoordinate --outSAMattributes All --quantMode GeneCounts
        '''
