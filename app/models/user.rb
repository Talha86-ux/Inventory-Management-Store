# frozen_string_literal: true

class User < InventoryRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :companies
  has_one_attached :avatar

  attr_accessor :remove_avatar

  before_save :skip_remove_when_uploading
  after_save :purge_avatar_if_requested

  def initials
    source = name.presence || email.to_s
    parts = source.to_s.split(/\s+/).reject(&:blank?)
    if parts.size >= 2
      "#{parts.first[0]}#{parts.last[0]}".upcase
    else
      source.to_s[0, 2].upcase
    end
  end

  private

  def skip_remove_when_uploading
    return unless avatar.attached? && avatar.attachment&.new_record?

    self.remove_avatar = false
  end

  def purge_avatar_if_requested
    return unless ActiveModel::Type::Boolean.new.cast(remove_avatar)

    avatar.purge if avatar.attached?
  end
end

