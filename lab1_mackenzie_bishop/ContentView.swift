import SwiftUI

struct ContentView: View {
    @State private var currentNumber: Int = Int.random(in: 2...100)
    @State private var correctAnswers: Int = 0
    @State private var wrongAnswers: Int = 0
    @State private var attempts: Int = 0

    @State private var feedbackSymbol: String? = nil
    @State private var feedbackColor: Color = .green
    @State private var didAnswerCurrentQuestion: Bool = false

    @State private var showSummaryDialog: Bool = false
    @State private var timeRemaining: Int = 5

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(.systemTeal).opacity(0.12), Color.white],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 28) {
                VStack(spacing: 8) {
                    Text("Prime Number Game")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text("Time left: \(timeRemaining)s")
                        .font(.headline)
                        .foregroundColor(timeRemaining <= 2 ? .red : .primary)
                }
                .padding(.top, 20)

                Spacer()

                Text("\(currentNumber)")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .foregroundColor(.teal)

                VStack(spacing: 16) {
                    Button(action: {
                        submitAnswer(userSaysPrime: true)
                    }) {
                        Text("Prime")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.teal.opacity(0.15))
                            .foregroundColor(.teal)
                            .cornerRadius(14)
                    }
                    .disabled(didAnswerCurrentQuestion)

                    Button(action: {
                        submitAnswer(userSaysPrime: false)
                    }) {
                        Text("Not Prime")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange.opacity(0.15))
                            .foregroundColor(.orange)
                            .cornerRadius(14)
                    }
                    .disabled(didAnswerCurrentQuestion)
                }
                .padding(.horizontal, 24)

                if let feedbackSymbol {
                    Image(systemName: feedbackSymbol)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .foregroundColor(feedbackColor)
                        .transition(.scale)
                }

                Spacer()

                VStack(spacing: 8) {
                    HStack {
                        Label("Correct: \(correctAnswers)", systemImage: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Spacer()
                    }

                    HStack {
                        Label("Wrong: \(wrongAnswers)", systemImage: "xmark.circle.fill")
                            .foregroundColor(.red)
                        Spacer()
                    }

                    HStack {
                        Label("Attempts: \(attempts)", systemImage: "number.circle.fill")
                            .foregroundColor(.blue)
                        Spacer()
                    }
                }
                .padding()
                .background(Color(.systemBackground).opacity(0.9))
                .cornerRadius(16)
                .shadow(radius: 4)
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
        .onReceive(timer) { _ in
            handleTimerTick()
        }
        .alert("10 Attempts Completed", isPresented: $showSummaryDialog) {
            Button("Continue") {
                resetRoundCounters()
            }
        } message: {
            Text("Correct answers: \(correctAnswers)\nWrong answers: \(wrongAnswers)")
        }
    }

    private func handleTimerTick() {
        guard !showSummaryDialog else { return }

        if didAnswerCurrentQuestion {
            return
        }

        if timeRemaining > 1 {
            timeRemaining -= 1
        } else {
            recordWrongByTimeout()
        }
    }

    private func submitAnswer(userSaysPrime: Bool) {
        guard !didAnswerCurrentQuestion else { return }

        didAnswerCurrentQuestion = true
        let actualIsPrime = isPrime(currentNumber)

        if userSaysPrime == actualIsPrime {
            correctAnswers += 1
            feedbackSymbol = "checkmark"
            feedbackColor = .green
        } else {
            wrongAnswers += 1
            feedbackSymbol = "xmark"
            feedbackColor = .red
        }

        attempts += 1
        moveToNextStep()
    }

    private func recordWrongByTimeout() {
        guard !didAnswerCurrentQuestion else { return }

        didAnswerCurrentQuestion = true
        wrongAnswers += 1
        attempts += 1
        feedbackSymbol = "xmark"
        feedbackColor = .red
        moveToNextStep()
    }

    private func moveToNextStep() {
        if attempts % 10 == 0 {
            showSummaryDialog = true
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                nextQuestion()
            }
        }
    }

    private func nextQuestion() {
        currentNumber = Int.random(in: 2...100)
        timeRemaining = 5
        didAnswerCurrentQuestion = false

        withAnimation {
            feedbackSymbol = nil
        }
    }

    private func resetRoundCounters() {
        correctAnswers = 0
        wrongAnswers = 0
        attempts = 0
        nextQuestion()
    }

    private func isPrime(_ number: Int) -> Bool {
        if number < 2 { return false }
        if number == 2 { return true }
        if number % 2 == 0 { return false }

        let maxDivisor = Int(Double(number).squareRoot())
        if maxDivisor < 3 { return true }

        for divisor in stride(from: 3, through: maxDivisor, by: 2) {
            if number % divisor == 0 {
                return false
            }
        }
        return true
    }
}

#Preview {
    ContentView()
}
