process FLAIR_CORRECT {
    tag "$meta.id"
    label 'process_high'

    conda "${moduleDir}/environment.yml"
    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/flair:3.0.0b1--pyhdfd78af_0' :
        'quay.io/biocontainers/flair:3.0.0b1--pyhdfd78af_0' }"

    input:
    tuple val(meta) , path(bed)
    tuple val(meta2), path(genome)
    tuple val(meta3), path(gtf)
    path(chromsizes), stageAs: 'chromsizes.txt'

    output:
    tuple val(meta), path("${prefix}_all_corrected.bed")       , emit: bed
    tuple val(meta), path("${prefix}_all_inconsistent.bed")    , emit: inconsistent, optional: true
    tuple val("${task.process}"), val('flair'), eval("flair --version | sed 's/flair //'"), topic: versions, emit: versions_flair

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    prefix = task.ext.prefix ?: "${meta.id}"
    def gtf_arg = gtf ? "-f ${gtf}" : ""
    
    """
    flair correct \\
        -q ${bed} \\
        -g ${genome} \\
        ${gtf_arg} \\
        -c ${chromsizes} \\
        -t ${task.cpus} \\
        -o ${prefix} \\
        $args

    """

    stub:
    prefix = task.ext.prefix ?: "${meta.id}"
    """
    touch ${prefix}_all_corrected.bed
    touch ${prefix}_all_inconsistent.bed

    """
}
