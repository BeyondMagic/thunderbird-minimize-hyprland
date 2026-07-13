# Minimize on Close Add-on for Thunderbird

.PHONY: xpi xpi-unsupported clean clobber install-native uninstall-native

xpi: dist/minimizeonclose.xpi
xpi-unsupported: dist/minimizeonclose-unsupported.xpi

install-native: native-host/thunderbird_notify.json native-host/thunderbird_notify.py
	mkdir -p ~/.thunderbird/native-messaging-hosts
	cp native-host/thunderbird_notify.json ~/.thunderbird/native-messaging-hosts/
	chmod +x native-host/thunderbird_notify.py
	@echo "Native messaging host installed. Make sure the path in thunderbird_notify.json is correct for your system."

uninstall-native:
	rm -f ~/.thunderbird/native-messaging-hosts/thunderbird_notify.json

clean:
	rm -Rf build

clobber: clean
	rm -Rf dist

SRCFILES := $(shell find src -type f \
	-not -path 'src/manifest.json' \
	-not -name '.*' \
	)

NATIVEFILES := $(shell find native-host -type f -name '*.py' -o -name '*.json')

build/version.txt: .git/index $(SRCFILES) $(NATIVEFILES) LICENSE
	mkdir -p "$(@D)"
	git describe --match='v[0-9]*' --dirty=+ | sed -e 's/^v//g' -e 's/-.*//g' > "$@"

build/manifest.json: src/manifest.json build/version.txt
	sed -e "s/__BUILD_version__/$(shell cat build/version.txt)/g" "$<" > "$@"

dist/minimizeonclose.xpi: $(SRCFILES) $(NATIVEFILES) build/manifest.json LICENSE
	mkdir -p "$(@D)"
	rm -f "$@"
	cd src ; zip -9X "../$@" $(SRCFILES:src/%=%)
	cd build ; zip -9X "../$@" manifest.json
	cd native-host ; zip -9X "../$@" $(NATIVEFILES:native-host/%=%)
	zip -9X "$@" LICENSE

build/unsupported/manifest.json: src/manifest.json build/version.txt
	mkdir -p "$(@D)"
	sed -e "s/__BUILD_version__/$(shell cat build/version.txt)-unsupported/g" \
	    -e 's/"strict_max_version": "[^"]*"/"strict_max_version": "*"/g' \
	    "$<" > "$@"

dist/minimizeonclose-unsupported.xpi: $(SRCFILES) $(NATIVEFILES) build/unsupported/manifest.json LICENSE
	mkdir -p "$(@D)"
	rm -f "$@"
	cd src ; zip -9X "../$@" $(SRCFILES:src/%=%)
	cd build/unsupported ; zip -9X "../../$@" manifest.json
	cd native-host ; zip -9X "../$@" $(NATIVEFILES:native-host/%=%)
	zip -9X "$@" LICENSE
