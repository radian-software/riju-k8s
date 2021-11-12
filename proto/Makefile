.PHONY: all
all: go

.PHONY: go
go:
	@rm -rf out/go
	@mkdir -p out/go
	protoc *.proto --go_out=out/go
