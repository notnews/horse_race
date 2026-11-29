.PHONY: restore analysis check test ci-docker

# renv installs the locked packages here on both the host and in the container.
export R_LIBS_USER := $(CURDIR)/.r-library

restore:
	@mkdir -p "$(R_LIBS_USER)"
	Rscript --vanilla -e 'if (!requireNamespace("renv", quietly=TRUE)) install.packages("renv", repos="https://cloud.r-project.org"); renv::restore(library=Sys.getenv("R_LIBS_USER"), prompt=FALSE)'

analysis:
	Rscript --vanilla scripts/01_tables.R
	Rscript --vanilla scripts/02_figures.R

test:
	Rscript --vanilla tests/check.R

check: analysis
	$(MAKE) test

ci-docker:
	docker run --rm -v "$(CURDIR):/work:ro" -w /tmp/project rocker/r-ver:4.6.0 \
		sh -ec 'apt-get update -qq && apt-get install -y --no-install-recommends zlib1g-dev; \
			tar -C /work --exclude=.git --exclude=.r-library -cf - . | tar -xf -; make restore check'
