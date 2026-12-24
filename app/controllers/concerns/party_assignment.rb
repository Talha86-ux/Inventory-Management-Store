module PartyAssignment
  extend ActiveSupport::Concern

  private

  def assign_registered_party(record, company:, party_class:, name:, email:, cnic:, error_prefix:)
    unless company
      record.errors.add(:base, "A company must be assigned before saving this record.")
      return
    end

    if name.to_s.strip.blank?
      record.errors.add(:"#{error_prefix}_name", "can't be blank")
    end
    if party_class.normalize_cnic(cnic).blank?
      record.errors.add(:"#{error_prefix}_cnic", "can't be blank")
    end
    return if record.errors.any?

    party = party_class.register_for(company, name: name, email: email, cnic: cnic)
    if party.save
      yield party
    else
      party.errors.each do |attribute, message|
        record.errors.add(:"#{error_prefix}_#{attribute}", message)
      end
    end
  end
end
