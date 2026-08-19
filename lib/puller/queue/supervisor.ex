defmodule Puller.Queue.Supervisor do
  @moduledoc false
  defmacro __using__(opts) do
    queue = Keyword.fetch!(opts, :queue)
    size = Keyword.fetch!(opts, :size) || Application.fetch_env!(:puller, :queues_num)

    quote location: :keep do
      @queue unquote(queue)
      use Supervisor

      defp define_supervisor(queue_id) do
        Supervisor.child_spec(
          {@queue, name: name(queue_id), id: queue_id},
          id: "#{@queue}_queue_#{queue_id}" |> String.to_atom()
        )
      end

      def start_link(init_state) do
        Supervisor.start_link(__MODULE__, init_state, name: __MODULE__)
      end

      def name(queue_id) do
        {:via, Registry, {Module.concat(@queue, Registry), registry_name(queue_id)}}
      end

      @spec registry_name(integer()) :: {atom(), integer()}
      def registry_name(id), do: {@queue, id}

      defp get_children(workers_num) do
        workers =
          0..(workers_num - 1)
          |> Enum.map(fn id ->
            define_supervisor(id)
          end)

        [
          {Module.concat(@queue, Router), size: Enum.count(workers)}
          | [
              Registry.child_spec(keys: :unique, name: Module.concat(@queue, Registry))
              | workers
            ]
        ]
      end

      @impl true
      def init(_opts) do
        case unquote(size) do
          queues_num when is_number(queues_num) ->
            get_children(queues_num)
            |> Supervisor.init(strategy: :one_for_one)

          _ ->
            raise "Setup number value for :puller, :queues_num"
        end
      end
    end
  end
end
