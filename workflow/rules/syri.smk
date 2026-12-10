rule minimap2_for_syri:
    """
    params recommeded by syri: https://schneebergerlab.github.io/syri/pipeline.html
    """
    input:
        query = lambda wc: expand(rules.prep_mullers_for_variant_calling.output.fa,species=wc.qspecies),
        ref = lambda wc: expand(rules.prep_mullers_for_variant_calling.output.fa,species=wc.rspecies),
    output:
        aln = temp("results/minimap2-for-syri/{qspecies}_vs_{rspecies}.sam"),
        paf = "results/minimap2-for-syri/{qspecies}_vs_{rspecies}.paf"
    resources:
        mem_mb = 64000,
        runtime = 30,
        cpus_per_task = 32,
    threads: 32
    shell:
        """
        minimap2 -ax asm10 --eqx -t{threads} {input.ref} {input.query} > {output.aln}
        paftools.js sam2paf {output.aln} > {output.paf}
        """

rule sort_for_syri:
    input:
        sam = rules.minimap2_for_syri.output.aln,
    output:
        bam = "results/minimap2-for-syri/{qspecies}_vs_{rspecies}.sort.bam",
        bai = "results/minimap2-for-syri/{qspecies}_vs_{rspecies}.sort.bam.bai"
    threads:
        48
    resources:
        runtime=45,
        mem_mb=128000,
        cpus_per_task=48
    shell:
        """
        samtools sort -m2G -@ {threads} -O BAM -o {output.bam} {input.sam} && \
        samtools index -@ {threads} {output.bam}
        """


# rule syri:
#     input:
#         aln = rules.sort_for_syri.output.bam,
#         ref = lambda wc: expand(rules.prep_mullers_for_variant_calling.output.fa,species=wc.rspecies),
#         query = lambda wc: expand(rules.prep_mullers_for_variant_calling.output.fa,species=wc.qspecies),
#     output:
#         #mapids = "results/syri/{qspecies}_vs_{rspecies}/mapids.txt",
#         tsv =  "results/syri/{qspecies}_vs_{rspecies}/syri.out",
#         summary = "results/syri/{qspecies}_vs_{rspecies}/syri.summary",
#         vcf = "results/syri/{qspecies}_vs_{rspecies}/syri.vcf",
#     params:
#         odir = "results/syri/{qspecies}_vs_{rspecies}",
#     #container:
#     #    "docker://quay.io/biocontainers/syri:1.7.0--py310hdbdd923_0"
#     resources:
#         mem_mb = 64000,
#         runtime = 30,
#         cpus_per_task = 4,
#     threads: 4
#     shell:
#         """
#         mkdir -p {params.odir}
#         ln -s $(realpath {input.aln}) {params.odir}/
#         ln -s $(realpath {input.ref}) {params.odir}/
#         ln -s $(realpath {input.query}) {params.odir}/
#         cd {params.odir}
#         syri -c $(basename {input.aln}) \
#             -r $(basename {input.ref}) -q $(basename {input.query})\
#             --nosnp -F B --nc {threads}
#         rm $(basename {input.aln}) $(basename {input.ref}) $(basename {input.query})
#         """    

rule syri_with_snps:
    """
    example here shows use of -m flag for delta-filter, which we also used to create
    the nucmer delta file
    """
    input:
        aln = rules.sort_for_syri.output.bam,
        bai = rules.sort_for_syri.output.bai,
        ref = lambda wc: expand(rules.prep_mullers_for_variant_calling.output.fa,species=wc.rspecies),
        query = lambda wc: expand(rules.prep_mullers_for_variant_calling.output.fa,species=wc.qspecies),
        delta = rules.nucmer_delta_filter.output.delta,
    output:
        #mapids = "results/syri/{qspecies}_vs_{rspecies}/mapids.txt",
        tsv =  "results/syri-with-snps/{qspecies}_vs_{rspecies}/syri.out",
        summary = "results/syri-with-snps/{qspecies}_vs_{rspecies}/syri.summary",
        vcf = "results/syri-with-snps/{qspecies}_vs_{rspecies}/syri.vcf",
    params:
        odir = "results/syri-with-snps/{qspecies}_vs_{rspecies}",
    resources:
        mem_mb = 64000,
        runtime = 30,
        cpus_per_task = 8,
    threads: 8
    shell:
        """
        mkdir -p {params.odir}
        ln -s $(realpath {input.aln}) {params.odir}/
        ln -s $(realpath {input.ref}) {params.odir}/
        ln -s $(realpath {input.query}) {params.odir}/
        ln -s $(realpath {input.delta}) {params.odir}/
        cd {params.odir}
        syri -c $(basename {input.aln}) \
            -r $(basename {input.ref}) \
            -q $(basename {input.query})\
            -d $(basename {input.delta}) \
            -f \
            -F B --nc {threads}
        rm $(basename {input.aln}) $(basename {input.ref}) $(basename {input.query})
        """    
