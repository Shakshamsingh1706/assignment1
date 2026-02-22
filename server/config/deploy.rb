lock "~> 3.18.0"

set :application, "spree"
set :repo_url, ENV.fetch("REPO_URL", "git@github.com:example/spree.git")
set :branch, ENV.fetch("BRANCH", "master")
set :deploy_to, "/var/www/spree"
set :rbenv_type, :user
set :rbenv_ruby, File.read(".ruby-version").strip
set :rbenv_prefix, "RBENV_ROOT=#{fetch(:rbenv_path)} RBENV_VERSION=#{fetch(:rbenv_ruby)} #{fetch(:rbenv_path)}/bin/rbenv exec"
set :rbenv_map_bins, %w[rake gem bundle ruby rails]
set :keep_releases, 5
set :linked_files, %w[config/database.yml config/master.key .env]
set :linked_dirs, %w[log tmp/pids tmp/cache tmp/sockets public/system storage]
set :bundle_bins, %w[rake rails]
set :rails_env, "production"
set :migration_role, :app
set :migration_servers, -> { primary(fetch(:migration_servers)) }
set :conditionally_migrate, true
set :assets_roles, %i[web app]
set :assets_prefix, "assets"

namespace :deploy do
  after :migrating, :prepare_db
  task :prepare_db do
    on roles(:app) do
      within release_path do
        with rails_env: fetch(:rails_env) do
          execute :rake, "db:prepare"
        end
      end
    end
  end
end

after "deploy:published", "deploy:restart"
namespace :deploy do
  task :restart do
    invoke "puma:restart"
  end
end
