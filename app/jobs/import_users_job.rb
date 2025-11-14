class ImportUsersJob < ApplicationJob
  queue_as :default

  def perform(import_id, current_user_id)
    import = Import.find(import_id)
    import.update(status: :processing)

    file_path = ActiveStorage::Blob.service.send(:path_for, import.file.key)

    require "roo"

    spreadsheet = Roo::Spreadsheet.open(file_path)
    sheet = spreadsheet.sheet(0)

    import.update(total_rows: [sheet.last_row - 1, 0].max)

    processed = 0
    failed = 0

    (2..sheet.last_row).each do |n|
      row = sheet.row(n)

      full_name = row[0]&.to_s&.strip
      email     = row[1]&.to_s&.strip
      password  = row[2]&.to_s&.strip.presence || SecureRandom.hex(8)
      role      = row[3]&.to_s&.strip.presence || "user"

      next if full_name.blank? || email.blank?

      user = User.find_or_initialize_by(email: email)
      user.assign_attributes(
        full_name: full_name,
        password: password,
        password_confirmation: password,
        role: role
      )

      if user.save
        processed += 1
      else
        failed += 1
      end

      # Update progress
      import.update(processed_rows: processed + failed)
      broadcast_progress(import)
    end

    import.update(status: :finished)

  rescue => e
    import.update(status: :failed)
    Rails.logger.error e.message
  end

  private

  def broadcast_progress(import)
    ActionCable.server.broadcast(
      "imports_#{import.id}",
      {
        processed: import.processed_rows,
        total: import.total_rows,
        status: import.status
      }
    )
  end
end

