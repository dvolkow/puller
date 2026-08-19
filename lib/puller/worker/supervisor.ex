defmodule Puller.Worker.Supervisor do
  @moduledoc false
  defmacro __using__(opts) do
    worker = Keyword.fetch!(opts, :worker)
    size = Keyword.fetch!(opts, :size) || Application.fetch_env!(:puller, :workers_num)

    quote location: :keep do
      @worker unquote(worker)
      use Supervisor

      defp define_supervisor(worker_id) do
        Supervisor.child_spec(
          {@worker, name: name(worker_id), id: worker_id},
          id: "#{@worker}_worker_#{worker_id}" |> String.to_atom()
        )
      end

      def start_link(init_state) do
        Supervisor.start_link(__MODULE__, init_state, name: __MODULE__)
      end

      def name(worker_id) do
        {:via, Registry, {@worker.Registry, registry_name(worker_id)}}
      end

      @spec registry_name(integer()) :: {atom(), integer()}
      def registry_name(id), do: {@worker, id}

      defp get_children(workers_num) do
        workers =
          0..(workers_num - 1)
          |> Enum.map(fn id ->
            define_supervisor(id)
          end)

        [
          Registry.child_spec(keys: :unique, name: @worker.Registry)
          | workers
        ]
      end

      @impl true
      def init(opts) do
        case unquote(size) do
          workers_num when is_number(workers_num) ->
            get_children(workers_num)
            |> Supervisor.init(strategy: :one_for_one)

          _ ->
            raise "Setup number value for :puller, :workers_num"
        end
      end
    end
  end
end
