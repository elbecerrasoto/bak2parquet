IMG := bak2parquet_img
CON := bak2parquet_con
FULL := data/your_database.bak


.PHONY: help
help:
	bat Makefile || cat Makefile


.PHONY all:
all: image
	docker run -it --rm \
		--name $(CON) \
		-v "$(PWD):/usr/src/app" \
		-w /usr/src/app \
		$(IMG) bash -c "./populate.sh $(FULL) && python3 ./dumper.py"


.PHONY: image
image: Dockerfile
	docker buildx build -t $(IMG) .
