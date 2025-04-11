RSpec.shared_examples 'valid user validator' do |user|
  it 'is invalid without a name' do
    user.name = nil
    expect(user).not_to be_valid
    expect(user.errors[:name]).to include("can't be blank")
  end

  it 'is invalid without an email' do
    user.email = nil
    expect(user).not_to be_valid
    expect(user.errors[:email]).to include("can't be blank")
  end

  it 'is invalid without a phone' do
    user.phone = nil
    expect(user).not_to be_valid
    expect(user.errors[:phone]).to include("can't be blank")
  end

  it 'rejects an invalid email format' do
    user.email = 'invalid_email'
    expect(user).not_to be_valid
    expect(user.errors[:email]).to include('is invalid')
  end

  it 'accepts a valid email format' do
    user.email = 'valid@example.com'
    user.validate
    expect(user.errors[:email]).to be_empty
  end

  it 'is invalid with duplicate email (case-insensitive)' do
    User.create!(name: 'Test', email: 'User@Example.com', phone: '123456')
    user.email = 'user@example.com'
    expect(user).not_to be_valid
    expect(user.errors[:email]).to include('has already been taken')
  end
end
