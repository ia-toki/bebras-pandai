WEB_BASE_HREF ?= /
WEB_ORIGIN ?= https://bebras-pandai.atnanahidiw.workers.dev
WEB_OUTPUT ?= build/web

format:
	@echo "╠ Formatting the project..."
	@dart format .
	@echo "╠ Project has been formatted"

clean: 
	@echo "╠ Cleaning the project..."
	@flutter clean

build_runner:
	@echo "╠ Running the build runner on the project..."
	@flutter pub run build_runner build --delete-conflicting-outputs
	@echo "╠ Build runner successed!"

init:
	@echo "╠ Initialize the project..."
	make clean
	@flutter pub get
	make build_runner
	@echo "╠ Initialize successed!"

release:
	make init
	@flutter pub run flutter_launcher_icons
	@flutter build appbundle

dev:
	@flutter run lib/main.dart

build_apk:
	@flutter build apk

build_web:
	@flutter build web --base-href "$(WEB_BASE_HREF)app/" --output "$(WEB_OUTPUT)/app" \
		--no-web-resources-cdn --dart-define=BEBRAS_ASSET_BASE=data/ \
		--dart-define=BEBRAS_PDF_VIEWER=pdfjs/web/viewer.html
	@python3 tool/prepare_web_pdfs.py "$(WEB_OUTPUT)/app"
	@mkdir -p "$(WEB_OUTPUT)/app/data"
	@rm -rf "$(WEB_OUTPUT)/app/data/bebras_task_asset"
	@cp -R ../data/bebras_task_asset "$(WEB_OUTPUT)/app/data/"
	@cd "$(WEB_OUTPUT)/app" && find . -type f ! -path './data/bebras_task_asset/*' \
		! -name .last_build_id ! -name service-worker.js ! -name precache.json ! -name '*.map' ! -name '*.symbols' ! -name flutter_service_worker.js \
		| sed 's#^\./##' | sort \
		| python3 -c 'import json,sys;print(json.dumps(sys.stdin.read().splitlines()))' \
		> precache.json
	@cp ../web/app-onboard/index.html ../web/app-onboard/styles.css \
		../web/app-onboard/onboard.js "$(WEB_OUTPUT)/"
	@cp -R ../web/app-onboard/assets "$(WEB_OUTPUT)/"
	@mkdir -p "$(WEB_OUTPUT)/app-onboard"
	@cp ../web/app-onboard/redirect.html "$(WEB_OUTPUT)/app-onboard/index.html"
	@# Link previews read the initial HTML and need absolute URLs.
	@for page in "$(WEB_OUTPUT)/index.html" "$(WEB_OUTPUT)/app/index.html"; do \
		sed '/property="og:/s|content="https://[^/]*/|content="$(WEB_ORIGIN)$(WEB_BASE_HREF)|' \
			"$$page" > "$$page.tmp" && mv "$$page.tmp" "$$page" || exit 1; \
	done

.PHONY: format clean build_runner init dev build_apk build_web
