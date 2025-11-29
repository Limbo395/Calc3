//
//  ContentView.swift
//  Calc3
//
//  Solar Power Plant Profit Calculator
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = SolarProfitViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    headerSection
                    
                    // Input Section
                    inputSection
                    
                    // Action Buttons
                    actionButtons
                    
                    // Error Message
                    if let error = viewModel.errorMessage {
                        errorCard(message: error)
                    }
                    
                    // Results
                    if let result = viewModel.result {
                        resultsSection(result: result)
                    }
                    
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "sun.max.fill")
                .font(.system(size: 48))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.orange, .yellow],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .orange.opacity(0.4), radius: 8, x: 0, y: 4)
            
            Text("Калькулятор прибутку")
                .font(.title.bold())
                .foregroundColor(.primary)
            
            Text("Сонячна електростанція")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 16)
    }
    
    // MARK: - Input Section
    
    private var inputSection: some View {
        VStack(spacing: 0) {
            sectionHeader(title: "Вхідні дані", icon: "slider.horizontal.3")
                .cornerRadius(12)
            
            VStack(spacing: 12) {
                InputFieldRow(
                    label: "Номінальна потужність (Pс)",
                    unit: "МВт",
                    text: $viewModel.nominalPowerText
                )
                
                Divider().padding(.horizontal, 8)
                
                InputFieldRow(
                    label: "σ₁ до вдосконалення",
                    unit: "МВт",
                    text: $viewModel.sigma1Text
                )
                
                Divider().padding(.horizontal, 8)
                
                InputFieldRow(
                    label: "σ₂ після вдосконалення",
                    unit: "МВт",
                    text: $viewModel.sigma2Text
                )
                
                Divider().padding(.horizontal, 8)
                
                InputFieldRow(
                    label: "Допустима похибка δ",
                    unit: "%",
                    text: $viewModel.deltaPercentText
                )
                
                Divider().padding(.horizontal, 8)
                
                InputFieldRow(
                    label: "Тариф",
                    unit: "грн/кВт·год",
                    text: $viewModel.pricePerKWhText
                )
                
                Divider().padding(.horizontal, 8)
                
                InputFieldRow(
                    label: "Кількість годин",
                    unit: "год",
                    text: $viewModel.hoursText
                )
            }
            .padding(16)
            .background(Color(.systemBackground))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Action Buttons
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            // Calculate Button
            Button(action: viewModel.calculate) {
                HStack {
                    Image(systemName: "function")
                    Text("Розрахувати")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [.blue, .blue.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            
            HStack(spacing: 12) {
                // Variant 6 Example Button
                Button(action: viewModel.applyVariant6Example) {
                    HStack {
                        Image(systemName: "doc.text.fill")
                        Text("Перевірка (КП)")
                            .fontWeight(.medium)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.orange.opacity(0.15))
                    .foregroundColor(.orange)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                    )
                }
                
                // Clear Button
                Button(action: viewModel.clearAll) {
                    HStack {
                        Image(systemName: "trash")
                        Text("Очистити")
                            .fontWeight(.medium)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.red.opacity(0.1))
                    .foregroundColor(.red)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.red.opacity(0.3), lineWidth: 1)
                    )
                }
            }
        }
    }
    
    // MARK: - Error Card
    
    private func errorCard(message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
            Text(message)
                .font(.subheadline)
                .foregroundColor(.red)
            Spacer()
        }
        .padding(12)
        .background(Color.red.opacity(0.1))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.red.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Results Section
    
    private func resultsSection(result: ProfitComparison) -> some View {
        VStack(spacing: 16) {
            // Before Improvement
            scenarioResultCard(
                title: "До вдосконалення",
                subtitle: "з σ₁",
                result: result.before,
                accentColor: .orange
            )
            
            // After Improvement
            scenarioResultCard(
                title: "Після вдосконалення",
                subtitle: "з σ₂",
                result: result.after,
                accentColor: .green
            )
            
            // Comparison
            comparisonCard(result: result)
        }
    }
    
    // MARK: - Scenario Result Card
    
    private func scenarioResultCard(
        title: String,
        subtitle: String,
        result: ScenarioResult,
        accentColor: Color
    ) -> some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Circle()
                    .fill(accentColor)
                    .frame(width: 12, height: 12)
            }
            .padding(16)
            .background(accentColor.opacity(0.1))
            
            // Results Grid
            VStack(spacing: 12) {
                // Energy Distribution
                HStack {
                    ResultItem(
                        label: "Без небалансів",
                        value: viewModel.formatPercent(result.pOk),
                        unit: "%",
                        valueColor: .green
                    )
                    Spacer()
                    ResultItem(
                        label: "З небалансами",
                        value: viewModel.formatPercent(result.pBad),
                        unit: "%",
                        valueColor: .red
                    )
                }
                
                Divider()
                
                // Energy Values
                HStack {
                    ResultItem(
                        label: "Енергія (норм.)",
                        value: viewModel.formatEnergy(result.wOk),
                        unit: "МВт·год"
                    )
                    Spacer()
                    ResultItem(
                        label: "Енергія (небал.)",
                        value: viewModel.formatEnergy(result.wBad),
                        unit: "МВт·год"
                    )
                }
                
                Divider()
                
                // Financial Results
                HStack {
                    ResultItem(
                        label: "Дохід",
                        value: viewModel.formatCurrencyThousands(result.revenue),
                        unit: "тис. грн",
                        valueColor: .green
                    )
                    Spacer()
                    ResultItem(
                        label: "Штраф",
                        value: viewModel.formatCurrencyThousands(result.penalty),
                        unit: "тис. грн",
                        valueColor: .red
                    )
                }
                
                Divider()
                
                // Net Result
                HStack {
                    Text("Чистий результат")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(viewModel.formatCurrencyThousands(result.netProfit)) тис. грн")
                        .font(.headline)
                        .foregroundColor(result.netProfit >= 0 ? .green : .red)
                }
            }
            .padding(16)
            .background(Color(.systemBackground))
        }
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    // MARK: - Comparison Card
    
    private func comparisonCard(result: ProfitComparison) -> some View {
        VStack(spacing: 0) {
            sectionHeader(title: "Порівняння", icon: "chart.bar.fill")
                .cornerRadius(12)
            
            VStack(spacing: 16) {
                // Delta Profit
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Зміна прибутку (ΔП)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text("\(viewModel.formatCurrency(result.deltaProfit)) грн")
                            .font(.title2.bold())
                            .foregroundColor(result.deltaProfit >= 0 ? .green : .red)
                    }
                    
                    Spacer()
                    
                    if let percent = result.deltaProfitPercent {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Зміна у %")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            HStack(spacing: 4) {
                                Image(systemName: percent >= 0 ? "arrow.up.circle.fill" : "arrow.down.circle.fill")
                                    .foregroundColor(percent >= 0 ? .green : .red)
                                Text("\(String(format: "%.1f", abs(percent)))%")
                                    .font(.title3.bold())
                                    .foregroundColor(percent >= 0 ? .green : .red)
                            }
                        }
                    }
                }
                
                Divider()
                
                // Conclusion
                conclusionView(result: result)
            }
            .padding(16)
            .background(Color(.systemBackground))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Conclusion View
    
    private func conclusionView(result: ProfitComparison) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                Text("Висновок")
                    .font(.headline)
            }
            
            Text(generateConclusion(result: result))
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.yellow.opacity(0.1))
        .cornerRadius(10)
    }
    
    // MARK: - Helper Views
    
    private func sectionHeader(title: String, icon: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
            Text(title)
                .font(.headline)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.blue.opacity(0.1))
    }
    
    // MARK: - Conclusion Generation
    
    private func generateConclusion(result: ProfitComparison) -> String {
        var parts: [String] = []
        
        // Profitability status before
        if result.before.netProfit >= 0 {
            parts.append("До вдосконалення станція була прибутковою: \(viewModel.formatCurrencyThousands(result.before.netProfit)) тис. грн.")
        } else {
            parts.append("До вдосконалення станція була збитковою: \(viewModel.formatCurrencyThousands(result.before.netProfit)) тис. грн.")
        }
        
        // Profitability status after
        if result.after.netProfit >= 0 {
            parts.append("Після вдосконалення станція прибуткова: \(viewModel.formatCurrencyThousands(result.after.netProfit)) тис. грн.")
        } else {
            parts.append("Після вдосконалення станція залишається збитковою: \(viewModel.formatCurrencyThousands(result.after.netProfit)) тис. грн.")
        }
        
        // Improvement analysis
        if result.isImproved {
            if let percent = result.deltaProfitPercent {
                parts.append("Вдосконалення прогнозу збільшило прибуток на \(viewModel.formatCurrency(result.deltaProfit)) грн (\(String(format: "%.1f", percent))%).")
            } else {
                parts.append("Вдосконалення прогнозу збільшило прибуток на \(viewModel.formatCurrency(result.deltaProfit)) грн.")
            }
        } else if result.deltaProfit < 0 {
            parts.append("Вдосконалення погіршило результат на \(viewModel.formatCurrency(abs(result.deltaProfit))) грн.")
        } else {
            parts.append("Вдосконалення не змінило фінансовий результат.")
        }
        
        return parts.joined(separator: " ")
    }
}

// MARK: - Input Field Row

struct InputFieldRow: View {
    let label: String
    let unit: String
    @Binding var text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 8) {
                TextField("0", text: $text)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(width: 70, alignment: .leading)
            }
        }
    }
}

// MARK: - Result Item

struct ResultItem: View {
    let label: String
    let value: String
    let unit: String
    var valueColor: Color = .primary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            HStack(spacing: 4) {
                Text(value)
                    .font(.subheadline.bold())
                    .foregroundColor(valueColor)
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}
