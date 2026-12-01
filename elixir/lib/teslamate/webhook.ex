defmodule TeslaMate.Webhook do
  use Tesla, only: [:post]

  require Logger

  adapter Tesla.Adapter.Finch, name: TeslaMate.HTTP, receive_timeout: 10_000

  plug Tesla.Middleware.JSON

  def notify(url, %{} = payload) when is_binary(url) and url != "" do
    Task.start(fn -> deliver(url, payload) end)
    :ok
  end

  def notify(_url, _payload), do: :ok

  defp deliver(url, payload) do
    case post(url, payload) do
      {:ok, %Tesla.Env{status: status}} when status in 200..299 ->
        Logger.info("Webhook delivered (#{status}): #{payload[:type]}")

      {:ok, %Tesla.Env{status: status}} ->
        Logger.warning("Webhook delivery failed with status #{status}: #{payload[:type]}")

      {:error, reason} ->
        Logger.warning("Webhook delivery failed: #{inspect(reason)}")
    end
  end
end
