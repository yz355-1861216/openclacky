class License < ApplicationRecord
  belongs_to :license_plan
  has_many :activated_devices, dependent: :destroy

  validates :key, presence: true, uniqueness: true
  validates :status, inclusion: { in: %w[unused active expired] }

  before_validation :generate_key, on: :create

  scope :unused, -> { where(status: 'unused') }
  scope :active, -> { where(status: 'active') }
  scope :expired, -> { where(status: 'expired') }

  def activate!(device_id, device_info = {})
    return false if activated_devices.count >= device_limit

    transaction do
      activated_devices.create!(
        device_id: device_id,
        device_info: device_info,
        activated_at: Time.current,
        last_seen_at: Time.current
      )
      update!(
        status: 'active',
        activated_at: Time.current,
        expires_at: Time.current + license_plan.validity_days.days
      )
    end
    true
  end

  def expired?
    expires_at.present? && expires_at < Time.current
  end

  private

  def generate_key
    self.key ||= "#{SecureRandom.hex(2).upcase}-#{SecureRandom.hex(2).upcase}-#{SecureRandom.hex(2).upcase}-#{SecureRandom.hex(2).upcase}"
  end
end
