defmodule Mix.Tasks.Puller.Gen.Worker do
  use Mix.Task

  @shortdoc "Generates Worker module for Puller"
  @moduledoc """
  Generates a Worker module with its Supervisor for Puller.

  Usage:
      mix puller.gen.worker MyApp.Worker

  This will create:
      - lib/my_app/worker.ex
      - lib/my_app/worker/supervisor.ex
  """

  def run([queue_module]) do
    module_parts = String.split(queue_module, ".")
    app_name = get_app_name()

    create_worker_file(module_parts, app_name)
    create_supervisor_file(module_parts, app_name)

    Mix.shell().info("""
    Generated Worker module #{queue_module}

    Add to your application supervisor:

        children = [
          # ...
          #{queue_module}.Supervisor,
        ]
    """)
  end

  def run(_) do
    Mix.raise("""
    Expected: mix puller.gen.worker ModuleName

    Example: mix puller.gen.worker MyApp.Worker
    """)
  end

  defp get_app_name do
    Mix.Project.config()[:app] |> to_string()
  end

  defp create_worker_file(module_parts, app_name) do
    module_name = Enum.join(module_parts, ".")
    file_path = "lib/#{app_name}/#{module_path(module_parts)}.ex"

    content = """
    defmodule #{module_name} do
      use Puller.Worker,
        worker: #{module_name}

      @impl true
      def callback(_meta) do
        Logger.info("[#{inspect(self())}] callback has been called")
        # or nil
        :ok
      end

      @impl true
      def before_init(_opts) do
        nil
      end
    end
    """

    create_file(file_path, content)
  end

  defp create_supervisor_file(module_parts, app_name) do
    module_name = Enum.join(module_parts, ".")
    file_path = "lib/#{app_name}/#{module_path(module_parts)}/supervisor.ex"

    content = """
    defmodule #{module_name}.Supervisor do
      use Puller.Worker.Supervisor,
        worker: #{module_name},
        size: Application.fetch_env!(:puller, :workers_num)
    end
    """

    create_file(file_path, content)
  end

  defp module_path(parts) do
    parts
    # Убираем имя приложения (MyApp)
    |> Enum.drop(1)
    |> Enum.map(&String.downcase/1)
    |> Enum.join("/")
  end

  defp create_file(path, content) do
    dir = Path.dirname(path)

    unless File.exists?(dir) do
      File.mkdir_p!(dir)
    end

    if File.exists?(path) do
      Mix.shell().warn("File #{path} already exists, skipping")
    else
      File.write!(path, content)
      Mix.shell().info("Created #{path}")
    end
  end
end
