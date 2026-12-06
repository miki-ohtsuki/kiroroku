class BackfillKirorokusForExistingUsers < ActiveRecord::Migration[8.1]
  class MigrationKiroroku < ActiveRecord::Base
    self.table_name = "kirorokus"
  end

  def up
    # 岐路録が存在しないユーザーのIDを取得する
    user_ids = select_values(<<~SQL)
      SELECT users.id
      FROM users
      LEFT JOIN kirorokus ON kirorokus.user_id = users.id
      WHERE kirorokus.id IS NULL
    SQL

    # 対象ユーザーに岐路録を生成する
    user_ids.each do |user_id|
      MigrationKiroroku.create!(
        user_id: user_id,
        publication_status: 0,
        share_token: SecureRandom.base58(24)
      )
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
