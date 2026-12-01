defmodule TeslaMate.Repo.Migrations.AddWebhookSettings do
  use Ecto.Migration

  def change do
    alter table(:settings) do
      add(:webhook_url, :string)
      add(:unavailable_alert_threshold, :integer, null: false, default: 5)
    end
  end
end
