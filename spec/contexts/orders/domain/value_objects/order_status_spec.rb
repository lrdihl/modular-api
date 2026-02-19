require 'rails_helper'

RSpec.describe Orders::Domain::ValueObjects::OrderStatus do
  describe "#initialize" do
    context "com valores válidos" do
      %w[pending confirmed shipped delivered cancelled].each do |status|
        it "aceita status '#{status}'" do
          expect { described_class.new(status) }.not_to raise_error
        end
      end
    end

    context "com valor inválido" do
      it "levanta ArgumentError" do
        expect { described_class.new("invalid") }.to raise_error(ArgumentError, /Invalid status/)
      end

      it "levanta ArgumentError para string vazia" do
        expect { described_class.new("") }.to raise_error(ArgumentError)
      end

      it "levanta ArgumentError para nil" do
        expect { described_class.new(nil) }.to raise_error(ArgumentError)
      end
    end
  end

  describe "#can_transition_to?" do
    context "de pending" do
      subject { described_class.new("pending") }

      it { expect(subject.can_transition_to?("confirmed")).to be true }
      it { expect(subject.can_transition_to?("cancelled")).to be true }
      it { expect(subject.can_transition_to?("shipped")).to   be false }
      it { expect(subject.can_transition_to?("delivered")).to be false }
      it { expect(subject.can_transition_to?("pending")).to   be false }
    end

    context "de confirmed" do
      subject { described_class.new("confirmed") }

      it { expect(subject.can_transition_to?("shipped")).to    be true }
      it { expect(subject.can_transition_to?("cancelled")).to  be true }
      it { expect(subject.can_transition_to?("pending")).to    be false }
      it { expect(subject.can_transition_to?("delivered")).to  be false }
    end

    context "de shipped" do
      subject { described_class.new("shipped") }

      it { expect(subject.can_transition_to?("delivered")).to  be true }
      it { expect(subject.can_transition_to?("cancelled")).to  be false }
      it { expect(subject.can_transition_to?("confirmed")).to  be false }
      it { expect(subject.can_transition_to?("pending")).to    be false }
    end

    context "de delivered" do
      subject { described_class.new("delivered") }

      it { expect(subject.can_transition_to?("cancelled")).to  be false }
      it { expect(subject.can_transition_to?("shipped")).to    be false }
      it { expect(subject.can_transition_to?("pending")).to    be false }
      it { expect(subject.can_transition_to?("confirmed")).to  be false }
    end

    context "de cancelled" do
      subject { described_class.new("cancelled") }

      it { expect(subject.can_transition_to?("pending")).to    be false }
      it { expect(subject.can_transition_to?("confirmed")).to  be false }
      it { expect(subject.can_transition_to?("shipped")).to    be false }
      it { expect(subject.can_transition_to?("delivered")).to  be false }
    end
  end

  describe "#cancellable?" do
  it { expect(described_class.new("pending")).to    be_cancellable }
  it { expect(described_class.new("confirmed")).to  be_cancellable }
  it { expect(described_class.new("shipped")).not_to    be_cancellable }
  it { expect(described_class.new("delivered")).not_to  be_cancellable }
  it { expect(described_class.new("cancelled")).not_to  be_cancellable }
end

  describe "#==" do
    it "é igual a outro OrderStatus com mesmo valor" do
      expect(described_class.new("pending")).to eq(described_class.new("pending"))
    end

    it "não é igual a OrderStatus com valor diferente" do
      expect(described_class.new("pending")).not_to eq(described_class.new("confirmed"))
    end

    it "não é igual a uma string" do
      expect(described_class.new("pending")).not_to eq("pending")
    end
  end

  describe "#to_s" do
    it "retorna o valor como string" do
      expect(described_class.new("pending").to_s).to eq("pending")
    end
  end

  describe "predicates" do
    it { expect(described_class.new("pending")).to    be_pending }
    it { expect(described_class.new("confirmed")).to  be_confirmed }
    it { expect(described_class.new("shipped")).to    be_shipped }
    it { expect(described_class.new("delivered")).to  be_delivered }
    it { expect(described_class.new("cancelled")).to  be_cancelled }
  end
end