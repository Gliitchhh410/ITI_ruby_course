require 'time'

module Logger 
  def log_info(msg)
    write_log("info", msg)
  end

  def log_warning(msg)
    write_log("warning", msg)
  end

  def log_error(msg)
    write_log("error", msg)
  end


  private 
  def write_log(type, message)
    File.open("app.log", "a") do |file|
      file.puts("#{Time.now.iso8601} -- #{type} -- #{message}")
    end
  end
end

class NoBalanceError < StandardError; end


class User
  attr_accessor :name, :balance


  def initialize(name, balance)
    @name = name
    @balance = balance
  end
end

class Transaction
  attr_reader :user, :amount

  def initialize(user, amount)
    @user = user
    @amount = amount
  end
end


class Bank
  def process_transactions(transactions, &block)
    raise NotImplementedError, "Must Implement Method!!??!!"
  end
end

class CBABank < Bank
  include Logger

  def initialize(users)
    @users = users
  end

  def process_transactions(transactions, &block)
    transactions.each do |tr|
      user = tr.user
      amount = tr.amount
      
      begin 

        unless @users.include?(user)
          raise "#{user.name} not exist in the bank!!"
        end

        new_balance = user.balance + amount
        if new_balance < 0
          raise NoBalanceError, "Not Enough Balance"
        end
        

        user.balance = new_balance
        log_info("User #{user.name} transaction with value #{amount} succeeded")

        if user.balance == 0
          log_warning("#{user.name} has 0 balance")
        end

        block.call("success", tr, nil)
      
      rescue => e

        log_error("User #{user.name} transaction with value #{amount} failed with message #{e.message}")
        block.call("error", tr, e.message)
      end
    end
  end
end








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

cba_bank = CBABank.new(users)

cba_bank.process_transactions(transactions) do |status, tr, reason|
  if status == "success"
    puts "Call endpoint for success of User #{tr.user.name} transaction with value #{tr.amount}"
  else
    puts "Call endpoint for failure of User #{tr.user.name} transaction with value #{tr.amount} with reason #{reason}"
  end
end


