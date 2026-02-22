# This configuration file will be evaluated by Puma. The top-level methods that
# are invoked here are part of Puma's configuration DSL. For more information
# about methods provided by the DSL, see https://puma.io/puma/Puma/DSL.html.

max_threads_count = ENV.fetch("RAILS_MAX_THREADS", 5)
min_threads_count = ENV.fetch("RAILS_MIN_THREADS") { max_threads_count }
threads min_threads_count, max_threads_count

if ENV["RAILS_ENV"] == "production"
  bind "unix:///var/www/spree/shared/tmp/sockets/puma.sock"
  workers ENV.fetch("WEB_CONCURRENCY", 2)
  threads 3, 3
  preload_app!

  stdout_redirect(
    "/var/www/spree/shared/log/puma_stdout.log",
    "/var/www/spree/shared/log/puma_stderr.log",
    true
  )
  pidfile "/var/www/spree/shared/tmp/pids/puma.pid"

  before_fork do
    ActiveRecord::Base.connection_pool.disconnect! if defined?(ActiveRecord)
  end

  on_worker_boot do
    ActiveRecord::Base.establish_connection if defined?(ActiveRecord)
  end
else
  port ENV.fetch("PORT", 3000)
  plugin :tmp_restart
  plugin :solid_queue if ENV["SOLID_QUEUE_IN_PUMA"]
  pidfile ENV["PIDFILE"] if ENV["PIDFILE"]
end
