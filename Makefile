.PHONY: build preview check clean

build:
	sh site/build.sh

preview:
	sh site/preview.sh

check:
	sh site/check-links.sh

clean:
	sh site/clean.sh
