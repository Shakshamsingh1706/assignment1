namespace :puma do
  def puma_pid_file
    File.join(shared_path, "tmp", "pids", "puma.pid")
  end

  def puma_role
    :app
  end

  desc "Start Puma"
  task :start do
    on roles(puma_role) do
      if test("[ -f /etc/systemd/system/puma.service ]")
        execute :sudo, "systemctl", "start", "puma"
      else
        within current_path do
          with rails_env: fetch(:rails_env) do
            execute :bundle, "exec puma", "-C", "config/puma.rb", "--daemon"
          end
        end
      end
    end
  end

  desc "Stop Puma"
  task :stop do
    on roles(puma_role) do
      if test("[ -f /etc/systemd/system/puma.service ]")
        execute :sudo, "systemctl", "stop", "puma"
      elsif test("[ -f #{puma_pid_file} ]")
        within current_path do
          with rails_env: fetch(:rails_env) do
            execute :bundle, "exec pumactl", "-S", puma_pid_file, "stop"
          end
        end
      end
    end
  end

  desc "Restart Puma"
  task :restart do
    on roles(puma_role) do
      if test("[ -f /etc/systemd/system/puma.service ]")
        execute :sudo, "systemctl", "restart", "puma"
      else
        invoke "puma:stop"
        sleep 2
        invoke "puma:start"
      end
    end
  end
end
