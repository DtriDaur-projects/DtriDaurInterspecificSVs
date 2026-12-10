rule prep_mullers_for_variant_calling:
    input:
        fa = lambda wc: config.get("REFS").get(wc.species)
    output:
        fa="results/seqs/mullers/{species}.fa",
    resources:
        mem_mb = 8000,
        runtime = 5,
        cpus_per_task = 1,
    shell:
        """
        seqkit grep -r -p "Muller" {input.fa} > {output.fa}
        """

localrules: get_all_seqs
rule get_all_seqs:
    input:
        fa = lambda wc: config.get("REFS").get(wc.species)
    output:
        fa="results/seqs/all/{species}.fa",
    shell:
        """
        cp {input.fa} {output.fa}
        """