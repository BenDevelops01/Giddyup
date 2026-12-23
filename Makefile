.PHONY: build install run clean

build:
	@bash Scripts/build.sh

install:
	@bash Scripts/build.sh --install

run: build
	@open build/Giddyup.app

clean:
	@rm -rf build
