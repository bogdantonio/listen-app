class RequireUniqueUsernames < ActiveRecord::Migration[8.1]
  def up
    # Accounts created before the username column existed have no username.
    execute "UPDATE users SET username = 'user_' || id WHERE username IS NULL OR username = ''"

    change_column_null :users, :username, false
    add_index :users, "lower(username)", unique: true, name: "index_users_on_lower_username"
  end

  def down
    remove_index :users, name: "index_users_on_lower_username"
    change_column_null :users, :username, true
  end
end
