# frozen_string_literal: true

class ErrorHandlingController < ActionController::API
  include Ocean::Api::ErrorHandling

  def validation_error
    UserParams.build!(params)
  end

  def record_invalid
    user = User.new.tap { it.errors.add(:id, :blank) }

    raise ActiveRecord::RecordInvalid, user
  end

  def not_found
    User.find_by_public_id!("user_missing")
  end

  def not_unique
    raise ActiveRecord::RecordNotUnique
  end

  def parameter_missing
    params.require(:user)
  end

  def parse_error
    params
  end
end
