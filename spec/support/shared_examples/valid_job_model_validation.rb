RSpec.shared_examples 'valid job validator' do |job_instance, valid_attributes|
  before { job_instance.assign_attributes(valid_attributes) }

  it 'is invalid without a title' do
    job_instance.title = nil
    expect(job_instance).not_to be_valid
    expect(job_instance.errors[:title]).to include("can't be blank")
  end

  it 'is invalid without a description' do
    job_instance.description = nil
    expect(job_instance).not_to be_valid
    expect(job_instance.errors[:description]).to include("can't be blank")
  end

  it 'is invalid without a status' do
    job_instance.status = nil
    expect(job_instance).not_to be_valid
    expect(job_instance.errors[:status]).to include("can't be blank")
  end

  it 'is invalid with a status not in STATUSES' do
    job_instance.status = 'archived'
    expect(job_instance).not_to be_valid
    expect(job_instance.errors[:status]).to include("is not included in the list")
  end

  it 'is valid with a status in STATUSES' do
    Job::STATUSES.each do |valid_status|
      job_instance.assign_attributes(valid_attributes.merge(status: valid_status))
      job_instance.validate
      expect(job_instance.errors[:status]).to be_empty
    end
  end
end
