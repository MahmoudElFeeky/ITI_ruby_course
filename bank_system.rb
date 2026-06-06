require 'time' # Required for formatted timestamps

# Logger Module to handle logging to app.log with the specified format
module Logger
  def log(type, message)
    timestamp = Time.now.strftime("%Y-%m-%dT%H:%M:%S%:z")
    log_entry = "#{timestamp} -- #{type} -- #{message}\n"
    
    # Append to the file
    File.open('app.log', 'a') do |file|
      file.write(log_entry)
    end
  end

  def log_info(message)
    log("info", message)
  end

  def log_warning(message)
    log("warning", message)
  end

  def log_error(message)
    log("error", message)
  end
end

# User Class
class User
  attr_reader :name, :balance

  def initialize(name, balance)
    @name = name
    @balance = balance
  end

  # should raise an error if balance goes below 0
  def update_balance(amount)
    if @balance + amount < 0
      raise StandardError, "Not enough balance"
    end
    @balance += amount
  end
end

# Transaction Class
class Transaction
  attr_reader :user, :value

  def initialize(user, value)
    @user = user
    @value = value
  end
end

# Abstract Bank Class
class Bank
  def process_transactions(transactions, &block)
    raise NotImplementedError, "Subclasses must implement the process_transactions method"
  end
end

# CBABank Class
class CBABank < Bank
  # Include the mixin
  include Logger 

  def initialize(bank_users)
    @bank_users = bank_users
  end

  def process_transactions(transactions, &block)
    # Log the start of processing with comma-separated transaction values
    transaction_values = transactions.map { |t| t.value }.join(", ")
    log_info("Processing is running for transactions: #{transaction_values}")

    transactions.each do |transaction|
      user = transaction.user
      value = transaction.value

      begin
        # Check if user belongs to the bank
        unless @bank_users.include?(user)
          raise StandardError, "#{user.name} not exist in the bank!!"
        end
        # Update balance (this will raise an error if it goes below 0)
        user.update_balance(value)
        # If successful, log info
        log_info("User #{user.name} transaction with value #{value} succeeded")
        # If balance hits 0 exactly, log warning
        if user.balance == 0
          log_warning("#{user.name} has 0 balance")
        end
        # Call the callback block with success
        block.call(:success, user, value, nil)

      rescue StandardError => e
        # if any error occurs, log error and call the callback block with failure
        log_error("User #{user.name} transaction with value #{value} failed with message #{e.message}")
        block.call(:failure, user, value, e.message)
      end
    end
  end
end


# Main Execution
File.write('app.log', '')

# Setup Data
users = [
  User.new("Ali", 200),
  User.new("Peter", 500),
  User.new("Manda", 100)
]

out_side_bank_users = [
  User.new("Menna", 400)
]

transactions = [
  Transaction.new(users[0], -20),
  Transaction.new(users[0], -30),
  Transaction.new(users[0], -50),
  Transaction.new(users[0], -100),
  Transaction.new(users[0], -100),
  Transaction.new(out_side_bank_users[0], -100)
]

# Initialize Bank
cba_bank = CBABank.new(users)

# Process transactions and pass a block
cba_bank.process_transactions(transactions) do |status, user, value, reason|
  if status == :success
    puts "Call endpoint for success of User #{user.name} transaction with value #{value}"
  elsif status == :failure
    puts "Call endpoint for failure of User #{user.name} transaction with value #{value} with reason #{reason}"
  end
end