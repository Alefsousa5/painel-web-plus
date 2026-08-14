.PHONY: dev test lint init-db

dev:
	APP_ENV=development SESSION_COOKIE_SECURE=false SYSTEM_HELPER_MODE=mock flask --app wsgi run --host=0.0.0.0 --port=5000 --debug

test:
	pytest -q

lint:
	ruff check .

init-db:
	flask --app wsgi db upgrade
