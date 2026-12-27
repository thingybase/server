# Requests are served by threads in a single process, which fits a 512 MB dyno.
# Active Record's pool size follows RAILS_MAX_THREADS in config/database.yml.
threads_count = Integer(ENV.fetch("RAILS_MAX_THREADS", 5))
threads threads_count, threads_count

# Each worker is another copy of the app in memory, and running any at all adds a
# supervisor process. Set WEB_CONCURRENCY to 2 or more on dynos with room for it.
workers_count = Integer(ENV.fetch("WEB_CONCURRENCY", 1))
if workers_count > 1
  workers workers_count
  preload_app!
end

port ENV.fetch("PORT", 3000)

# Allow puma to be restarted by `rails restart` command.
plugin :tmp_restart
