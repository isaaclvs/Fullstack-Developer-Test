class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  
  has_one_attached :avatar

  enum role: { user: 0, admin: 1 }

  validates :full_name, presence: true, length: { minimum: 3 }
  validates :avatar_image, format: { with: URI::DEFAULT_PARSER.make_regexp, allow_blank: true }

  after_initialize :set_default_role, if: :new_record?

  private

  def set_default_role
    self.role ||= :user
  end
end
