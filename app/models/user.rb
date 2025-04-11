class User < ApplicationRecord
  has_many :jobs, dependent: :destroy
  
  validates :name, presence: true
  validates :email, presence: true, uniqueness: {:case_sensitive => false}, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, presence: true

  def self.ransackable_attributes(auth_object = nil)
    %w[id name email phone]
  end
end
