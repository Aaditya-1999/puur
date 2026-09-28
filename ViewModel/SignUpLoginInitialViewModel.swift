//
//  SignUpLoginInitialViewModel.swift
//  Puur
//
//  Created by Aashima Anand on 13/11/20.
//

import Foundation


protocol SignUpLoginInitialViewModelDelegate: AnyObject {
    
}


final class SignUpLoginInitialViewModel {
    
    //MARK: PROPERTIES
    private var from: OnboardingInitiatedBy = .signup
    private weak var delegate: SignUpLoginInitialViewModelDelegate?
    private var survey: [Survey] = []
    //MARK: LIFE CYCLE
    init(initiatedBy: OnboardingInitiatedBy, delegate: SignUpLoginInitialViewModelDelegate, survey: [Survey] = []) {
        self.from = initiatedBy
        self.delegate = delegate
        self.survey = survey
    }
    //MARK: FUNCTIONS
    func isThisLogin() -> Bool {
        return from == .login
    }
    func getSurveyData() -> [Survey] {
        return survey
    }
    //MARK: IBACTIONS
}
//MARK: EXTENSIONS
