rule promer:
    """
    -b {params.breaklen} -l {params.minmatch} -c {params.mincluster} 
    """
    input:
        qry = collect(rules.get_all_seqs.output.fa,species="daur"),
        ref = collect(rules.get_all_seqs.output.fa,species="dtri"),
    output:
        delta = "results/promer/daur_vs_dtri.delta",
    params:
        #mincluster = 80,breaklen = 10,minmatch = 50,
        mincluster = 65,breaklen = 200,minmatch = 20,
        opfx = "results/promer/daur_vs_dtri",
    threads:
        1
    #container:
    #    "docker://quay.io/biocontainers/mummer4:4.0.0rc1--pl5321h1b792b2_2"
    resources:
        runtime=480,
        mem_mb=128000,
        cpus_per_task=1
    shell:
        """
        mkdir -p $(dirname {output.delta}) &&
        promer --mum -p {params.opfx} {input.ref} {input.qry}
        """

rule promer_delta_filter:  
    """  
    [https://mummer.sourceforge.net/manual/#snpdetection](https://mummer.sourceforge.net/manual/#snpdetection)  
    -m (mutually best, rearrangements) -g (mutually best, no rearrangements) -q (longest for query) -r (longest for reference)  
    """  
    input:
        delta = rules.promer.output.delta,
    output:  
        delta = "results/promer/daur_vs_dtri.filt_m.delta",
    threads:
        1
    resources:
        runtime=40,
        mem_mb=12000,
        cpus_per_task=1
    shell:
        """
        delta-filter -m {input.delta} > {output.delta}  
        """
  
rule promer_showcoords:  
    """  
    get file with eprcent identity  
    -l: include seq lenght
    -r sort by rerfernce
    -c include percent id
    -T tab delim
    """  
    input:  
        delta=rules.promer_delta_filter.output.delta,  
    output:  
        coords = "results/promer/daur_vs_dtri.filt_g.coords",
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