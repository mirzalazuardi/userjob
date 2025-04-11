class Job < ApplicationRecord
  STATUSES = ['pending', 'in_progress', 'completed']
  belongs_to :user
  
  validates :title, presence: true
  validates :description, presence: true
  validates :status, presence: true, inclusion: { in:  STATUSES } 

  def self.ransackable_attributes(auth_object = nil)
    %w[id title status user_id]
  end
end
