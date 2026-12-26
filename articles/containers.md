# Containers

**[Docker](https://www.docker.com/) and
[Apptainer](https://apptainer.org/) are required to build the containers
described below.**

## Apptainer/Singularity Image File

The analysis was performed using the
[Apptainer/Singularity](https://apptainer.org/)
`manemotionmultipletimescales.sif` image file. The image is a linux
container with the `manEmotionMultipleTimescales` package and all the
dependencies pre-installed.

To build the Apptainer/Singularity image file
(`manemotionmultipletimescales.sif`), run the following.

``` bash
apptainer pull manemotionmultipletimescales.sif docker://ijapesigan/manemotionmultipletimescales@sha256:e7ce715686ab14df51fcf449993bdfbcd876b47d38beb4d65e4f15888c5f4da2
```

## RStudio IDE Docker Container

To facilitate exploration of the package, we created a Docker container
based on the [Rocker Project](https://rocker-project.org/). The
`manEmotionMultipleTimescales` package and all the dependencies are
pre-installed and can be accessed in the browser using the `Rstudio`
IDE.

### Run

To launch `Rstudio Server`, run the following.

``` bash
docker run --rm -ti -e PASSWORD=yourpassword -p 127.0.0.1:8787:8787 ijapesigan/manemotionmultipletimescales@sha256:e7ce715686ab14df51fcf449993bdfbcd876b47d38beb4d65e4f15888c5f4da2
```

Open `http://localhost:8787` on your web browser to launch
`Rstudio Server`.

- username: rstudio
- password: yourpassword
