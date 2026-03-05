class SkillDownloadAggregationJob < ApplicationJob
  queue_as :default

  def perform
    # Process unprocessed download events
    SkillDownloadEvent.unprocessed.find_in_batches(batch_size: 1000) do |batch|
      aggregated = batch.group_by { |event| [event.skill_id, event.downloaded_at.to_date] }

      aggregated.each do |(skill_id, date), events|
        stat = SkillDailyStat.find_or_initialize_by(skill_id: skill_id, date: date)
        stat.download_count += events.size
        stat.save!
      end

      # Mark events as processed
      SkillDownloadEvent.where(id: batch.map(&:id)).update_all(processed: true)
    end
  end
end
