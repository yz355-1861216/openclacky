class SkillAuditLog < ApplicationRecord
  belongs_to :actor, polymorphic: true
  belongs_to :target, polymorphic: true, optional: true

  validates :action, presence: true

  scope :by_actor, ->(actor) { where(actor: actor) }
  scope :by_target, ->(target) { where(target: target) }
  scope :recent, -> { order(created_at: :desc) }

  def self.log(actor:, action:, target: nil, metadata: {})
    create!(
      actor: actor,
      action: action,
      target: target,
      metadata: metadata
    )
  end
end
