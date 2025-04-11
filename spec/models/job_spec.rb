require 'rails_helper'

RSpec.describe Job, type: :model do
  describe 'Associations' do
    it { should belong_to(:user) }
  end

  describe 'Validations' do
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:description) }
    it { should validate_presence_of(:status) }
    it { should validate_inclusion_of(:status).in_array(['pending', 'in_progress', 'completed']) }
  end

  describe 'Validations' do
    user = User.create(name: "Jane", email: "jane@example.com", phone: "123456") 
    valid_attrs = {title: 'Rails Developer',
                   description: 'Build things with Rails',
                   status: 'pending', user: user}
    subj = Job.new(**valid_attrs)

    it_behaves_like 'valid job validator', subj, valid_attrs
  end
end
