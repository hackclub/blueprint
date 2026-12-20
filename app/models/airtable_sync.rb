# == Schema Information
#
# Table name: airtable_syncs
#
#  id                     :bigint           not null, primary key
#  last_synced_at         :datetime
#  record_identifier      :string           not null
#  synced_attributes_hash :string
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  airtable_id            :string
#
# Indexes
#
#  index_airtable_syncs_on_record_identifier  (record_identifier) UNIQUE
#
class AirtableSync < ApplicationRecord
  def self.delete_record!(klass, record_id)
    identifier = "#{klass.name}##{record_id}"
    sync_record = find_by(record_identifier: identifier)
    return unless sync_record&.airtable_id.present?

    response = Faraday.delete("https://api.airtable.com/v0/#{klass.airtable_sync_base_id}/#{klass.airtable_sync_table_id}/#{sync_record.airtable_id}") do |req|
      req.headers = { "Authorization" => "Bearer #{ENV['AIRTABLE_PAT']}" }
    end

    Rails.logger.info("Airtable delete response: #{response.status} - #{response.body}")
    sync_record.destroy!
  rescue => e
    Rails.logger.error("Airtable delete failed for #{identifier}: #{e.message}")
  end
end
