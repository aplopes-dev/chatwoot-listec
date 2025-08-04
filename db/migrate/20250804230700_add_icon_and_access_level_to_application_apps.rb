class AddIconAndAccessLevelToApplicationApps < ActiveRecord::Migration[7.1]
  def change
    add_column :application_apps, :icon, :string, default: 'i-lucide-external-link'
    add_column :application_apps, :access_level, :string, default: 'all'

    # Add index for access_level for better query performance
    add_index :application_apps, :access_level
  end
end
