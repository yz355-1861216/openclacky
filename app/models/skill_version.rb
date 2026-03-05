class SkillVersion < ApplicationRecord
  belongs_to :skill
  has_many :skill_files, dependent: :destroy
  has_many :skill_version_tags, dependent: :destroy
  has_one_attached :zip_archive

  serialize :content, coder: JSON

  validates :version, presence: true
  validates :checksum, presence: true
  validate :version_must_be_greater_than_current, on: :create

  scope :published, -> { where.not(published_at: nil) }
  scope :latest, -> { order(published_at: :desc).first }

  def published?
    published_at.present?
  end

  def zip_download_url(expires_in: nil)
    return nil unless zip_archive.attached?

    blob = zip_archive.blob
    bucket   = ENV.fetch('STORAGE_BUCKET_NAME')
    region   = ENV.fetch('STORAGE_BUCKET_REGION')

    # Permanent public URL — no expiry, no signature
    "https://#{bucket}.s3.#{region}.amazonaws.com/#{blob.key}"
  end

  private

  def version_must_be_greater_than_current
    return unless skill && version.present?

    latest = skill.skill_versions.order(created_at: :desc).first
    return unless latest

    if Gem::Version.new(version) <= Gem::Version.new(latest.version)
      errors.add(:version, "must be greater than current version #{latest.version}")
    end
  rescue ArgumentError
    errors.add(:version, "must be a valid semantic version")
  end
end
