process QCREPORT {
    tag "$meta.id"
    label 'process_single'

    // TODO nf-core: See section in main README for further information regarding finding and adding container addresses to the section below.
    conda "${moduleDir}/environment.yml"
    container "${ workflow.containerEngine in ['singularity', 'apptainer'] && !task.ext.singularity_pull_docker_container ?
        'oras://community.wave.seqera.io/library/r-knitr_quarto_r-base_r-markdown:693e9543973c0c1b':
        'community.wave.seqera.io/library/quarto_r-base_r-knitr_r-rmarkdown:593f0938bae5fe7a' }"

    input:
    tuple val(meta), path(pngs)

    output:
    tuple val(meta), path("*.pdf"), emit: qc_report_pdf
    tuple val("${task.process}"), val('qcreport'), eval("quarto --version"), topic: versions, emit: versions_quarto

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    // TODO nf-core: Where possible, a command MUST be provided to obtain the version number of the software e.g. 1.10
    //               If the software is unable to output a version number on the command-line then it can be manually specified
    //               e.g. https://github.com/nf-core/modules/blob/master/modules/nf-core/homer/annotatepeaks/main.nf
    //               Each software used MUST provide the software name and version number in the YAML version file (versions.yml)
    // TODO nf-core: It MUST be possible to pass additional parameters to the tool as a command-line string via the "task.ext.args" directive
    // TODO nf-core: If the tool supports multi-threading then you MUST provide the appropriate parameter
    //               using the Nextflow "task" variable e.g. "--threads $task.cpus"
    // TODO nf-core: Please replace the example samtools command below with your module's command
    // TODO nf-core: Please indent the command appropriately (4 spaces!!) to help with readability ;)
    """
	# First fix file names
	
	for f in *.png; do
	  [ -e "$f" ] || continue
	  new="${f//[()]/}"
	  new="${new// /_}"
	  if [ "$f" != "$new" ]; then
		mv -n -- "$f" "$new"
	  fi
	done
	
    quarto \\
        render \\
		qc.qmd \\
        -o ${prefix}_qc_report.pdf \\
        -P sample_id:${prefix}
    """

    stub:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    """
    echo $args
    
    touch ${prefix}_qc_report.pdf
    """
}
