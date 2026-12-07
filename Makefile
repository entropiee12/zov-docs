.PHONY: build-pandoc clean-pandoc

build-pandoc:
	python3 site/build.py

clean-pandoc:
	rm -rf dist-pandoc
