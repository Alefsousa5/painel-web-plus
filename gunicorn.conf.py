import multiprocessing

bind = "unix:/run/userpanel/gunicorn.sock"
workers = min(multiprocessing.cpu_count() * 2 + 1, 5)
worker_class = "sync"
timeout = 30
graceful_timeout = 30
keepalive = 5
max_requests = 1000
max_requests_jitter = 100
accesslog = "-"
errorlog = "-"
capture_output = True
