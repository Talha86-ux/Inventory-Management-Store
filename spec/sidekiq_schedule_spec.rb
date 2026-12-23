require "rails_helper"

RSpec.describe "Low stock Sidekiq schedule" do
  it "runs twice a day with a 12 hour gap" do
    schedule = YAML.load_file(Rails.root.join("config/schedule.yml"))
    job = schedule.fetch("low_stock_check")

    expect(job["class"]).to eq("LowStockCheckWorker")
    expect(job["cron"]).to eq("0 8,20 * * *")
  end
end
