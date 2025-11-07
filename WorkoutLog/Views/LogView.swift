//
//  ContentView.swift
//  WorkoutLog
//
//  Created by Alec Hance on 7/27/25.
//

import SwiftUI

extension Date {
    func monthDayMultiline() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM\nd"
        return formatter.string(from: self)
    }
}

extension Array where Element: Workout {
    func sortedBy<T: Comparable>(_ key: (Element) -> T, ascending: Bool = true) -> [Element] {
        self.sorted {
            ascending ? key($0) < key($1) : key($0) > key($1)
        }
//        self.sorted { first, second in
//            ascending ? key(first) < key(second) : key(first) > key(second)
//        }
    }
}




struct LogView: View {
    var userVM: UserViewModel
    @State var showingSheet: Bool = false
    @State var inputName: String = ""
    @State var inputSets: String = ""
    @State var inputPRs: String = ""
    @State var inputDate: String = ""
    @State var inputMuscles: Set<Muscle> = []
    @State var showCardio: Bool = false
    @State var insertDate: Date = Date()
    @State var fbVM: FirebaseViewModel = FirebaseViewModel.vm
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                VStack {
                    topButtonHStack
                    Text("Log")
                        .font(.system(size: 35))
                        .bold()
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 10)
                    
                    belowTitleHStack.padding(.top, 4)
                    
                    Picker("", selection: $showCardio) {
                        Text("Lifts").tag(false)
                        Text("Cardio")
                            .tag(true)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .tint(.white)
                    .foregroundStyle(.red)
                    
                    ScrollView {
                        if !showCardio {
                            ForEach(userVM.lifts.sortedBy(\.date)) { workout in
                                NavigationLink(destination: LiftView(lift: workout, id: workout.id, userVM: userVM, inputMuscles: Set(workout.muscles)), label: {
                                    WorkoutCard(workout: workout)
                                })
                            }
                            if userVM.lifts.count == 0 {
                                liftPlaceholder
                            }
                        } else {
                            ForEach(userVM.cardios.sortedBy(\.name, ascending: true)) { cardio in
                                WorkoutCard(workout: cardio)
                            }
                            if userVM.cardios.isEmpty {
                                cardioPlaceholder
                            }
                        }
                    }
                    
                    //Spacer()
                }
                .padding(.horizontal, 10)
                .frame(width: geometry.size.width, height: geometry.size.height)
                .background(.black)
                .sheet(isPresented: $showingSheet) {
                    sheetView.background(Color(red: 0.1, green: 0.1, blue: 0.1))
                }
            }
        }
    }
    
    var cardioPlaceholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(red: 0.1, green: 0.1, blue: 0.1))
                .frame(height: UIScreen.main.bounds.height * 0.16)
            HStack {
                Text("Cardio Functionality Coming Soon").foregroundStyle(.white).font(.title)
            }
        }
    }
    
    var liftPlaceholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(red: 0.1, green: 0.1, blue: 0.1))
                .frame(height: UIScreen.main.bounds.height * 0.16)
            HStack {
                Text("Add a new lift!").foregroundStyle(.white).font(.title)
                Image(systemName: "plus.circle").foregroundStyle(.white).font(.system(size: 35)).padding()
            }
        }.onTapGesture {
            showingSheet = true
        }
    }
    
    var sheetView: some View {
        NavigationStack {
            VStack(alignment: .leading) {
                Button {
                    inputName = ""
                    inputSets = ""
                    inputPRs = ""
                    inputDate = ""
                    inputMuscles = []
                    insertDate = Date()
                    showingSheet.toggle()
                } label: {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(.cyan)
                }
                .padding(.bottom, 10)
                Text("Enter New Workout")
                    .font(.title)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(red: 0, green: 0, blue: 0))
                    VStack(alignment: .leading) {
                        TextField("", text: $inputName, prompt: Text("enter name").foregroundStyle(Color(red: 0.6, green: 0.6, blue: 0.6)))
                            .foregroundStyle(.white)
                        Rectangle().frame(height: 1).foregroundStyle(Color(red: 0.6, green: 0.6, blue: 0.6))
                        TextField("", text: $inputSets, prompt: Text("number of sets").foregroundStyle(Color(red: 0.6, green: 0.6, blue: 0.6)))
                            .foregroundStyle(.white)
                        Rectangle().frame(height: 1).foregroundStyle(Color(red: 0.6, green: 0.6, blue: 0.6))
                        TextField("", text: $inputPRs, prompt: Text("number of PRs").foregroundStyle(Color(red: 0.6, green: 0.6, blue: 0.6)))
                            .foregroundStyle(.white)
                        Rectangle().frame(height: 1).foregroundStyle(Color(red: 0.6, green: 0.6, blue: 0.6))
                        HStack {
                            Text("Muscles: ").foregroundStyle(Color(red: 0.6, green: 0.6, blue: 0.6))
                            NavigationLink(destination: MultiSelect(selectedMuscles: $inputMuscles), label: {
                                Text("Select Muscles")
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 6)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color(red: 0.15, green: 0.15, blue: 0.15)) // background color
                                    )
                            })
                        }
                        Rectangle().frame(height: 1).foregroundStyle(Color(red: 0.6, green: 0.6, blue: 0.6))
                        HStack {
                            DatePicker(
                                "Start Date:",
                                selection: $insertDate,
                                displayedComponents: [.date]
                            ).foregroundStyle(Color(red: 0.6, green: 0.6, blue: 0.6))
                                .colorScheme(.dark)
                            
                        }.frame(width: UIScreen.main.bounds.width * 0.55)
                        
                    }
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(25)
                    
                }
                Button {
                    showingSheet.toggle()
                    let tempLift = Lift(name: inputName, date: insertDate, numberSets: Int(inputSets) ?? -1, muscles: Array(inputMuscles), numberPRs: Int(inputPRs) ?? -1)
                    userVM.addLift(lift: tempLift)
                    Task {
                        await fbVM.addOrUpdateLift(lift: tempLift)
                    }
                    inputName = ""
                    inputSets = ""
                    inputPRs = ""
                    inputDate = ""
                    inputMuscles = []
                    insertDate = Date()
                } label: {
                    Text("Finish")
                        .foregroundStyle(.cyan)
                }.padding(.top, 20)
                    .frame(maxWidth: .infinity)
            }.padding(10).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(.black)
                
        }
    }
    
    var topButtonHStack: some View {
        HStack {
            Button {
                print("Clicked Edit")
            } label: {
                Text("Edit")
                    .foregroundStyle(.cyan)
            }
            
            Spacer()
            
            Button {
                print("Clicked plus")
                showingSheet.toggle()
            } label: {
                Image(systemName: "plus.circle")
                    .foregroundStyle(.cyan)
            }
        }
    }
    
    var belowTitleHStack: some View {
        HStack {
            Text("2025")
                .foregroundStyle(.gray)
            Spacer()
            Text("1 Workout")
                .foregroundStyle(.gray)
        }
    }
    
    
}

struct WorkoutCard: View {
    var workout: any Workout
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(red: 0.1, green: 0.1, blue: 0.1))
                .frame(height: UIScreen.main.bounds.height * 0.16)
            HStack(alignment: .top) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(.clear)
                        .stroke(.white)
                        .frame(width: UIScreen.main.bounds.width * 0.125, height: UIScreen.main.bounds.width * 0.125)
                        
                    VStack {
                        Text("\(workout.date.monthDayMultiline())")
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .padding(.top, 1)
                    }
                }.frame(width: UIScreen.main.bounds.width * 0.15, height: UIScreen.main.bounds.width * 0.15)
                    .padding(.trailing, 4)
                VStack(alignment: .leading) {
                    Text(workout.name)
                        .bold()
                        .font(.system(size: 25))
                        .foregroundStyle(.white)
                    Text(workout.topSummary)
                        .foregroundStyle(.white)
                    Text(workout.midSummary)
                        .foregroundStyle(.white)
                    Text(workout.botSummary)
                        .foregroundStyle(.white)
                }
                Spacer()
                Text("90 min")
                    .foregroundStyle(.gray)
            }.padding(10)
            
        }
    }
}

#Preview {
    let userVM = UserViewModel(
        cardios: [
            Cardio(name: "Seated Bike", date: Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date(), minutes: 30, calories: 300, maxHR: 150),
            Cardio(name: "Eliptical", date: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(), minutes: 45, calories: 400, maxHR: 140)
        ],
//        lifts: [
//            Lift(name: "Push", date: Calendar.current.date(byAdding: .day, value: 0, to: Date()) ?? Date(), numberSets: 15, muscles: [.chest, .biceps, .triceps], numberPRs: 2),
//            Lift(name: "Pull", date: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(), numberSets: 15, muscles: [.chest, .biceps, .triceps], numberPRs: 2),
//            Lift(name: "Legs", date: Calendar.current.date(byAdding: .day, value: 2, to: Date()) ?? Date(), numberSets: 15, muscles: [.chest, .biceps, .triceps], numberPRs: 2)
//        ]
        lifts: []
    )

    let fbVM = FirebaseViewModel.vm

    LogView(userVM: userVM)
}
