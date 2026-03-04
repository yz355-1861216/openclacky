class ActivatedDevice < ApplicationRecord
  belongs_to :license

  validates :device_id, presence: true, uniqueness: { scope: :license_id }

  def update_last_seen!
    update(last_seen_at: Time.current)
  end
end
