module ContactDetails
  extend ActiveSupport::Concern

  included do
    before_validation :normalize_contact_details

    validates :name, presence: true
    validates :cnic, presence: true, uniqueness: { scope: :company_id }
    validates :email, format: { with: URI::MailTo::EMAIL_REGEXP, message: "is invalid" }, allow_blank: true
  end

  class_methods do
    def normalize_cnic(value)
      digits = value.to_s.gsub(/\D/, "")
      digits.presence || value.to_s.strip
    end

    def register_for(company, name:, email:, cnic:)
      record = company.public_send(model_name.plural).find_or_initialize_by(cnic: normalize_cnic(cnic))
      record.name = name.to_s.strip
      submitted_email = email.to_s.strip
      record.email = submitted_email if submitted_email.present? || record.new_record?
      record
    end
  end

  private

  def normalize_contact_details
    self.name = name.to_s.strip.presence
    self.email = email.to_s.strip.presence
    self.cnic = self.class.normalize_cnic(cnic).presence
  end
end
