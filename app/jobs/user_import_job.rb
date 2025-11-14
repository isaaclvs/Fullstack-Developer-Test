class UserImportJob < ApplicationJob
  queue_as :default

  def perform(file_path, current_user_id)
    require 'roo'
    require 'securerandom'
    
    return unless File.exist?(file_path)
    
    current_user = User.find(current_user_id)
    
    begin
      spreadsheet = Roo::Spreadsheet.open(file_path)
      sheet = spreadsheet.sheet(0)
      
      return if sheet.last_row.nil? || sheet.last_row < 2 # Need at least header + 1 row
      
      total_rows = sheet.last_row - 1 # Subtract header row
      processed = 0
      failed = 0
      errors = []
      
      # Skip header row (row 1)
      (2..sheet.last_row).each do |row_num|
        begin
          row = sheet.row(row_num)
          
          # Skip empty rows
          next if row.all?(&:blank?)
          
          # Expected format: full_name, email, password, role (optional), avatar_image (optional)
          full_name = row[0]&.to_s&.strip
          email = row[1]&.to_s&.strip
          password = row[2]&.to_s&.strip.presence || SecureRandom.hex(8)
          role = row[3]&.to_s&.strip&.downcase&.presence || 'user'
          avatar_image = row[4]&.to_s&.strip.presence
          
          next if full_name.blank? || email.blank?
          
          # Validate role
          role = 'user' unless %w[user admin].include?(role)
          
          user = User.find_or_initialize_by(email: email)
          user.assign_attributes(
            full_name: full_name,
            password: password,
            password_confirmation: password,
            role: role,
            avatar_image: avatar_image
          )
          
          if user.save
            processed += 1
          else
            failed += 1
            errors << "Row #{row_num}: #{user.errors.full_messages.join(', ')}"
          end
        rescue StandardError => e
          failed += 1
          errors << "Row #{row_num}: #{e.message}"
          Rails.logger.error "Error processing row #{row_num}: #{e.message}"
        end
      end
      
      # Broadcast completion (will be used with ActionCable later)
      Rails.logger.info "Import completed: #{processed} processed, #{failed} failed out of #{total_rows} total rows"
      
      if errors.any?
        Rails.logger.warn "Import errors: #{errors.first(10).join('; ')}"
      end
      
    rescue StandardError => e
      Rails.logger.error "Import job failed: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
    ensure
      # Clean up temp file
      File.delete(file_path) if File.exist?(file_path)
    end
    
    { processed: processed, failed: failed, errors: errors.first(10) }
  end
end

