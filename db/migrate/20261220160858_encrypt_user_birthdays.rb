class EncryptUserBirthdays < ActiveRecord::Migration[8.1]
  class MigrationUser < ActiveRecord::Base
    self.table_name = "users"
  end

  class EncryptedMigrationUser < ActiveRecord::Base
    self.table_name = "users"
    attribute :birthday, :date
    encrypts :birthday
  end

  def up
    change_column :users, :birthday, :text

    MigrationUser.reset_column_information
    encrypted_type = EncryptedMigrationUser.type_for_attribute(:birthday)

    MigrationUser.where.not(birthday: nil).find_each do |user|
      ciphertext = encrypted_type.serialize(Date.iso8601(user.birthday))
      MigrationUser.where(id: user.id).update_all(birthday: ciphertext)
    end
  end

  def down
    encrypted_type = EncryptedMigrationUser.type_for_attribute(:birthday)

    MigrationUser.where.not(birthday: nil).find_each do |user|
      MigrationUser.where(id: user.id).update_all(birthday: encrypted_type.deserialize(user.birthday)&.iso8601)
    end

    change_column :users, :birthday, :date, using: "birthday::date"
  end
end
