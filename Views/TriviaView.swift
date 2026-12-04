//
//  TriviaView.swift
//  Here's Hingham!
//
//  Created by Cameron Conway on 11/9/26.
//

import SwiftUI
import AlertToast
import Firebase
import FirebaseCore
import FirebaseFirestore

struct TriviaView: View {
  @EnvironmentObject private var areasViewModel: AreasViewModel
  @EnvironmentObject private var placesViewModel: PlacesViewModel
  @State private var questions = Array(repeating: "", count: 10)
  @State private var answers = Array(repeating: "", count: 10)
  @State private var userAnswers = Array(repeating: "", count: 10)
  @State private var answer = ""
  @State private var showAnswer = false
  @State private var toastTimer: DispatchWorkItem?
  @FocusState private var editorFocused: Int?
  let shape = RoundedRectangle(cornerRadius: 18)
  
  var body: some View {
    ScrollView(.vertical, showsIndicators: true) {
      VStack(alignment: .leading, spacing: 2) {
        ForEach(0..<questions.count, id: \.self) { index in
          HStack {
            Text(questions[index])
              .font(.system(size: 16, weight: .bold))
              .padding(.top, 20)
              .padding(.bottom, 8)
          }
          TextEditor(text: $userAnswers[index])
            .focused($editorFocused, equals: index)
            .font(.system(size: 14))
            .frame(height: 40.0)
            .overlay(alignment: .topTrailing) {
              Button {
                if editorFocused != nil {
                  editorFocused = nil
                } else {
                  answer = answers[index]
                  showToast()
                }
              }
              label: {
                Image(systemName: editorFocused != nil ? editorFocused == index ? "checkmark.circle" : "" : "text.bubble")
              }
              .padding(.top, -30)
            }
        }
        HStack {
          Spacer()
          Button {
            Task {
              do {
                let db = Firestore.firestore()
                var answers = ""
                
                for index in 0..<userAnswers.count {
                  answers += "\(index + 1). \(userAnswers[index])\n"
                }
                
                try await db.collection("HinghamTrivia").addDocument(data: [
                    "answers": answers,
                    "createdAt": FieldValue.serverTimestamp()
                ])
                
                answer = "Your answers have been submitted. Send an email to\nsupport@cambuilt.com to see how you did!"
                showToast()
              } catch {
                print("Couldn't add trivia answers: \(error)")
              }
            }
          }
          label: {
            Text("Submit")
          }
          .buttonStyle(.borderedProminent)
          Spacer()
        }
        .padding(.top, 18)
        .padding(.bottom, 50)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(.top, 30)
    .padding(20)
    .background {
      shape
        .fill(.triviaBackground)
        .overlay {
          LinearGradient(
            stops: [
              .init(color: .white.opacity(0.14), location: 0),
              .init(color: .clear, location: 0.48),
              .init(color: .black.opacity(0.22), location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
          )
          .clipShape(shape)
        }
    }
    .overlay(alignment: .topTrailing) {
      Button {
        withAnimation(.easeInOut) {
          areasViewModel.showTriviaView = false
        }
      }
      label: {
         Image(systemName: "xmark.circle.fill")
          .font(.system(size: 24))
      }
      .foregroundColor(.white)
      .padding(10)
    }
    .overlay(alignment: .topLeading) {
      VStack {
        Image("HinghamTrivia")
          .resizable()
          .frame(width: 300, height: 38)
          .padding(.leading, 40)
          .padding(.top, 24)
          .padding(.bottom, 14)
      }
      .frame(height: 50)
    }
    .toast(
      isPresenting: $showAnswer,
      duration: 0,
      tapToDismiss: true,
      alert: {
        AlertToast(displayMode: .banner(.pop), type: .regular, title: "Answer", subTitle: answer)
      },
      completion: {
        toastTimer?.cancel()
        toastTimer = nil
      }
    )
    .task {
      questions[0] = "1. Which is the smallest house in Hingham?"
      answers[0] = "The smallest house is at 4 Green St Ct at 602 square feet. \nAn historic plaque on the house reads “The Littlest House.”\nThe house is part of what was once a fishing cottage \nenclave called “Kickapoo.”"
      questions[1] = "2. Joshua Wilder was best known for making what finely crafted item?"
      answers[1] = "Joshua Wilder (1786-1860) made tall case (grandfather) \nclocks, banjo clocks and dwarf (grandmother) clocks. \nYou'll find some fine examples at Delaney Antique Clocks\nin Boston. He lived at 605 Main St, Glad Tidings Plain."
      questions[2] = "3. Name the enslaved woman allowed to sit with three Thaxter sisters in New North Church."
      answers[2] = "Eliza, Katy and Anna Thaxter loved Lucretia Leonard so\nmuch, they threatened to attend church outside the front\ndoor unless Lucretia was allowed to sit with them instead\nof at her usual place in the “slave galleries.”"
      questions[3] = "4. Name the first ancestor of Abraham Lincoln in Colonial America who was also a Hingham resident."
      answers[3] = "Samuel Lincoln left England in 1637 at age 15 and settled\nin Hingham. He was a weaver by trade and his fourth son,\nblacksmith Mordecai Lincoln, continued the family line\nto the 16th U.S. President. He lived at 170 North St.\nin Hingham Square."
      questions[4] = "5. Name the tree in Hingham that is the second largest sycamore tree in Massachusetts."
      answers[4] = "The Buttonwood Tree was likely planted by printer Hosea\nSprague in 1793. It is the second largest sycamore tree in\nMassachusetts. The largest is the Buttonball Tree in\nSunderland, MA."
      questions[5] = "6. What was the original use of the yellow building called “Old Derby.” There are two good answers, but one use preceded the other."
      answers[5] = "Old Derby was the home of Derby Academy, founded in\n1784 by Sarah Derby. Before that, one of its principal uses\nwas as a dance hall."
      questions[6] = "7. World's End had three big plans for it that were never realized. What were they?"
      answers[6] = "In 1886, John Brewer commissioned noted landscape\ndesigner Frederick Law Olmstead to design a residential\nsubdivision, but the homes were never built. In 1945, the\nsite was proposed as the location for the United Nations\nheadquarters. In the mid 1960s, Boston Edison considered\nbuilding a nuclear power plant at World's End."
      questions[7] = "8. Which house in Hingham has its entire front covered with an American flag for the 4th of July?"
      answers[7] = "The Moses Whiton house at 409 Main St in Hingham\nCenter. The house has a tradition to drape the flag every\nJuly 4th and must be continued by every owner. The\ntradition was started by Edie Earle."
      questions[8] = "9. Name the Hingham Tory who owned Grape Island and allowed the British Army to use it shortly after the start of the American Revolution?"
      answers[8] = "Elisha Leavitt who lived at 105 North St. was a blacksmith\nand loyalist who permitted the British to use his island to\ngrow hay for their horses. The Battle of Grape Island\nensued in May, 1775 to drive the British off the island and\nburn all of the hay, but to bring back the cows."
      questions[9] = "10. General Benjamin Lincoln was:\nA. An ancestor of Abraham Lincoln\nB. A rail splitter in his youth.\nC. The General who accepted the surrender of the British Army at Yorktown, VA\nD. The one who fired the “shot heard ‘round the world” at the battle of Concord on April 19, 1775"
      answers[9] = "C"
//      for family in UIFont.familyNames.sorted() {
//          print("\(family): \(UIFont.fontNames(forFamilyName: family))")
//      }
    }
  }
  
  private func showToast() {
    toastTimer?.cancel()
    showAnswer = true
    editorFocused = nil

    let timer = DispatchWorkItem {
      withAnimation {
        showAnswer = false
      }
      toastTimer = nil
    }

    toastTimer = timer
    DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: timer)
  }
}
