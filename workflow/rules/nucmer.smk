rule nucmer:  
    """
    -b {params.breaklen} -l {params.minmatch} -c {params.mincluster} 
    """
    input:  
        qry = collect(rules.get_all_seqs.output.fa,species="daur"),
        ref = collect(rules.get_all_seqs.output.fa,species="dtri"),
    output:  
        delta = "results/nucmer/daur_vs_dtri.delta",  
    threads:  
        12
    resources:  
        runtime=120,  
        mem_mb=128000,  
        cpus_per_task=12
    params:
        mincluster = 35,breaklen = 1000,minmatch = 20,
    shell:  
        """  
        mkdir -p $(dirname {output.delta}) &&  
        nucmer --mum -t {threads} -p $(dirname {output.delta})/daur_vs_dtri {input.ref} {input.qry}
        """  
  
rule nucmer_delta_filter:  
    """  
    [https://mummer.sourceforge.net/manual/#snpdetection](https://mummer.sourceforge.net/manual/#snpdetection)  
    -g (mutually best) -q (longest for query) -r (longest for reference)  
    """  
    input:
        delta = rules.nucmer.output.delta,
    output:  
        delta = "results/nucmer/daur_vs_dtri.filt_m.delta",
    threads:
        1
    resources:
        runtime=20,
        mem_mb=12000,
        cpus_per_task=1
    shell:
        """
        delta-filter -m {input.delta} > {output.delta}  
        """
  
rule nucmer_showcoords:  
    """  
    get file with eprcent identity  
    -l: include seq lenght
    -r sort by rerfernce
    -c include percent id
    -T tab delim
    """  
    input:  
        delta=rules.nucmer_delta_filter.output.delta,  
    output:  
        coords = "results/nucmer/daur_vs_dtri.filt_m.coords",
    threads:
        1 
    resources:  
        runtime=20,
        mem_mb=12000,
        cpus_per_task=1
    shell:  
        """  
        show-coords -r -c -l -T -o {input.delta} > {output.coords}  
        """