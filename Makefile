all: swift-app

check-env:
ifndef ALPACA_SRC_DIR
	$(error ALPACA_SRC_DIR is not set. Point it to the local alpaca Go repo.)
endif

go-binary: check-env
	cd $(ALPACA_SRC_DIR) && CGO_ENABLED=1 go build -v -o $(CURDIR)/build/alpaca .

swift-app: go-binary
	ALPACA_BINARY=$(CURDIR)/build/alpaca xcodebuild -scheme PACTE -configuration Release SYMROOT=build build

clean:
	rm -rf build

.PHONY: all check-env go-binary swift-app clean
