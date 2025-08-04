# == Schema Information
#
# Table name: application_apps
#
#  id           :bigint           not null, primary key
#  access_level :string
#  content      :jsonb
#  icon         :string
#  title        :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  account_id   :bigint           not null
#  user_id      :bigint           not null
#
# Indexes
#
#  index_application_apps_on_account_id  (account_id)
#  index_application_apps_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (user_id => users.id)
#
class ApplicationApp < ApplicationRecord
  belongs_to :user
  belongs_to :account

  # Access level enum - defines who can see this application app
  enum access_level: {
    all_users: 'all',                    # All users (administrators, agents)
    administrators_only: 'administrators', # Only administrators
    agents_and_admins: 'agents'              # Administrators and agents
  }, _prefix: true

  validates :title, presence: true
  validates :icon, presence: true
  validates :access_level, presence: true, inclusion: { in: access_levels.keys }
  validate :validate_content
  validate :validate_icon_format

  # Scope to filter apps based on user role
  scope :accessible_by, ->(user) {
    case user.class.name
    when 'SuperAdmin', 'Administrator'
      all # Administrators can see all apps
    when 'Agent'
      where(access_level: ['all', 'agents'])
    else
      where(access_level: ['all']) # Other users can only see 'all' apps
    end
  }

  private

  def validate_icon_format
    return if icon.blank?

    # Validate that icon follows the expected format (i-lucide-* or i-heroicons-*)
    valid_icon_patterns = [
      /^i-lucide-[\w-]+$/,
      /^i-heroicons-[\w-]+$/,
      /^i-tabler-[\w-]+$/
    ]

    unless valid_icon_patterns.any? { |pattern| icon.match?(pattern) }
      errors.add(:icon, 'must be a valid icon class (e.g., i-lucide-external-link)')
    end
  end

  def validate_content
    has_invalid_data = self[:content].blank? || !self[:content].is_a?(Array)
    self[:content] = [] if has_invalid_data

    content_schema = {
      'type' => 'array',
      'items' => {
        'type' => 'object',
        'required' => %w[url type],
        'properties' => {
          'type' => { 'enum': ['frame'] },
          'url' => { '$ref' => '#/definitions/saneUrl' }
        }
      },
      'definitions' => {
        'saneUrl' => { 'format' => 'uri', 'pattern' => '^https?://' }
      },
      'additionalProperties' => false,
      'minItems' => 1
    }
    errors.add(:content, ': Invalid data') unless JSONSchemer.schema(content_schema.to_json).valid?(self[:content])
  end
end
