defmodule Mix.Tasks.Puller.Gen.Queue do
  use Mix.Task

  @shortdoc "Generates Queue module for Puller"
  @moduledoc """
  Generates a Queue module with its Supervisor and Router for Puller.

  Usage:
      mix puller.gen.queue MyApp.Queue

  This will create:
      - lib/my_app/queue.ex
      - lib/my_app/queue/supervisor.ex
      - lib/my_app/queue/router.ex
  """

  def run([queue_module]) do
    # Парсим имя модуля
    module_parts = String.split(queue_module, ".")
    app_name = get_app_name()

    # Создаем файлы
    create_queue_file(module_parts, app_name)
    create_supervisor_file(module_parts, app_name)
    create_router_file(module_parts, app_name)

    Mix.shell().info("""
    Generated Queue module #{queue_module}

    Add to your application supervisor:

        children = [
          # ...
          #{queue_module}.Supervisor,
        ]
    """)
  end

  def run(_) do
    Mix.raise("""
    Expected: mix puller.gen.queue ModuleName

    Example: mix puller.gen.queue MyApp.Queue
    """)
  end

  # Вспомогательные функции
  defp get_app_name do
    Mix.Project.config()[:app] |> to_string()
  end

  defp create_queue_file(module_parts, app_name) do
    module_name = Enum.join(module_parts, ".")
    file_path = "lib/#{app_name}/#{module_path(module_parts)}.ex"

    content = """
    defmodule #{module_name} do
      use Puller.Queue,
        queue: #{module_name}

      # Если нужна кастомная логика — добавь её сюда.
      # Например, можно переопределить handle_call или handle_cast.
    end
    """

    create_file(file_path, content)
  end

  defp create_supervisor_file(module_parts, app_name) do
    module_name = Enum.join(module_parts, ".")
    file_path = "lib/#{app_name}/#{module_path(module_parts)}/supervisor.ex"

    content = """
    defmodule #{module_name}.Supervisor do
      use Puller.Queue.Supervisor,
        queue: #{module_name},
        size: Application.fetch_env!(:puller, :queues_num)
    end
    """

    create_file(file_path, content)
  end

  defp create_router_file(module_parts, app_name) do
    module_name = Enum.join(module_parts, ".")
    file_path = "lib/#{app_name}/#{module_path(module_parts)}/router.ex"

    content = """
    defmodule #{module_name}.Router do
      use Puller.Queue.Router,
        queue: #{module_name}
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
