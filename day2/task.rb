module Logger
  LOG_FILE = "app.log"

  def log(type, message)
    File.open(LOG_FILE, "a") do |file|
      file.puts "#{Time.now.iso8601} -- #{type} -- #{message}"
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

require "time"

class User
  attr_reader :name
  attr_accessor :balance

  def initialize(name, balance)
    @name = name
    @balance = balance
  end
end

class Transaction
  attr_reader :user, :value

  def initialize(user, value)
    @user = user
    @value = value
  end

  def to_s
    "User #{user.name} transaction with value #{value}"
  end
end

class Bank
  def initialize
    raise NotImplementedError, "Bank is abstract" if self.class == Bank
  end

  def process_transactions(transactions, &block)
    raise NotImplementedError
  end
end

class CBABank < Bank
  include Logger

  def initialize(users)
    @users = users
  end

  def process_transactions(transactions, &callback)
    log_info(
      "Processing Transactions #{transactions.map(&:to_s).join(', ')}"
    )

    transactions.each do |transaction|
      begin
        unless @users.include?(transaction.user)
          raise "#{transaction.user.name} not exist in the bank!!"
        end

        new_balance = transaction.user.balance + transaction.value

        if new_balance < 0
          raise "Not enough balance"
        end

        transaction.user.balance = new_balance

        log_info("#{transaction} succeeded")

        if transaction.user.balance == 0
          log_warning("#{transaction.user.name} has 0 balance")
        end

        callback.call(
          "success of #{transaction}"
        )

      rescue => e
        log_error("#{transaction} failed with message #{e.message}")

        callback.call(
          "failure of #{transaction} with reason #{e.message}"
        )
      end
    end
  end
end

File.delete("app.log") if File.exist?("app.log")

users = [
  User.new("Ali", 200),
  User.new("Peter", 500),
  User.new("Manda", 100)
]

outside_bank_users = [
  User.new("Menna", 400)
]

transactions = [
  Transaction.new(users[0], -20),   # success
  Transaction.new(users[0], -30),   # success
  Transaction.new(users[0], -50),   # success
  Transaction.new(users[0], -100),  # success + warning (balance = 0)
  Transaction.new(users[0], -100),  # error
  Transaction.new(outside_bank_users[0], -100) # error
]

bank = CBABank.new(users)

bank.process_transactions(transactions) do |result|
  puts "Call endpoint for #{result}"
end