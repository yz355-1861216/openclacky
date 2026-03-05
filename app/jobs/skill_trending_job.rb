class SkillTrendingJob < ApplicationJob
  queue_as :default

  def perform
    TrendingCalculatorService.new.call
  end
end
