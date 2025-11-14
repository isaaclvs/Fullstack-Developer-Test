class Import < ApplicationRecord
  has_one_attached :file

  enum status: { pending: 0, processing: 1, finished: 2, failed: 3 }

  validates :file, presence: true

  after_initialize :set_default_status, if: :new_record?

  def set_default_status
    self.status ||= :pending
    self.processed_rows ||= 0
    self.total_rows ||= 0
  end
end
