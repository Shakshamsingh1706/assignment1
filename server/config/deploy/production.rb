set :stage, :production
set :rails_env, :production

server = ENV.fetch("DEPLOY_HOST", "localhost")
user = ENV["DEPLOY_USER"].presence || "deploy"
roles = ["#{user}@#{server}"]

role :app, roles
role :web, roles
role :db, roles

key_path = ENV["DEPLOY_SSH_KEY_PATH"] || "~/.ssh/id_rsa"
set :ssh_options, {
  user: user,
  keys: [File.expand_path(key_path)],
  forward_agent: false,
  auth_methods: %w[publickey]
}
