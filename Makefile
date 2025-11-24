build_test:
	sudo ubuntu-image classic --debug minimal-test.yaml
build:
	sudo ubuntu-image classic --debug classical-amd64.yaml
clean:
	rm *.img
	rm *.manifest
	