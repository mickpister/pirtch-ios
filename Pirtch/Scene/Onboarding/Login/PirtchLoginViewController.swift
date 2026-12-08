//
//  PirtchLoginViewController.swift
//  Pirtch
//
//  Created by Nathan Mattes on 09.11.22.
//

import UIKit
import PirtchSDK
import PirtchCore
import PirtchAsset
import AuthenticationServices
import PirtchLocalization

protocol PirtchLoginViewControllerDelegate: AnyObject {
    func backButtonPressed(_ viewController: PirtchLoginViewController)
}

enum PirtchLoginViewSection: Hashable {
    case servers
}

class PirtchLoginViewController: UIViewController {
    
    weak var delegate: PirtchLoginViewControllerDelegate?
    var dataSource: UITableViewDiffableDataSource<PirtchLoginViewSection, Pirtch.Entity.Server>?
    let viewModel: PirtchLoginViewModel
    let authenticationViewModel: AuthenticationViewModel
    var pirtchAuthenticationController: PirtchAuthenticationController?
    private let suggestedDomain: String?
    
    var contentView: PirtchLoginView {
        view as! PirtchLoginView
    }
    
    init(authenticationViewModel: AuthenticationViewModel, suggestedDomain: String?) {
        
        viewModel = PirtchLoginViewModel()
        self.authenticationViewModel = authenticationViewModel
        self.suggestedDomain = suggestedDomain
        
        super.init(nibName: nil, bundle: nil)
        viewModel.delegate = self
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    override func loadView() {
        let loginView = PirtchLoginView()
        
        navigationItem.leftBarButtonItem?.target = self
        navigationItem.leftBarButtonItem?.action = #selector(backButtonPressed(_:))
        
        loginView.searchTextField.addTarget(self, action: #selector(PirtchLoginViewController.textfieldDidChange(_:)), for: .editingChanged)
        loginView.tableView.delegate = self
        loginView.tableView.register(PirtchLoginServerTableViewCell.self, forCellReuseIdentifier: PirtchLoginServerTableViewCell.reuseIdentifier)

        view = loginView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShowNotification(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHideNotification(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        let dataSource = UITableViewDiffableDataSource<PirtchLoginViewSection, Pirtch.Entity.Server>(tableView: contentView.tableView) { [weak self] tableView, indexPath, itemIdentifier in
            guard let cell = tableView.dequeueReusableCell(withIdentifier: PirtchLoginServerTableViewCell.reuseIdentifier, for: indexPath) as? PirtchLoginServerTableViewCell,
                  let self else {
                fatalError("Wrong cell")
            }
            
            guard indexPath.row < self.viewModel.filteredServers.count else {
                /* avoid a crash in data race situation */
                return cell
            }
            
            let server = self.viewModel.filteredServers[indexPath.row]
            let isLastServer: Bool

            if let lastServer = self.viewModel.filteredServers.last {
                isLastServer = (lastServer == server)
            } else {
                isLastServer = false
            }
            
            cell.configure(domain: server.domain, separatorHidden: isLastServer)

            return cell
        }

        contentView.tableView.dataSource = dataSource
        self.dataSource = dataSource
        
        contentView.updateCorners()
        
        defer { setupNavigationBarBackgroundView() }
        setupOnboardingAppearance()
        
        title = L10n.Scene.Login.title
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        viewModel.updateServers()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        contentView.searchTextField.becomeFirstResponder()
    }
    
    //MARK: - Actions
    
    @objc func backButtonPressed(_ sender: Any) {
        contentView.searchTextField.resignFirstResponder()
        delegate?.backButtonPressed(self)
    }
    
    @objc func textfieldDidChange(_ textField: UITextField) {
        viewModel.filterServers(withText: textField.text)

        if let text = textField.text,
           let domain = AuthenticationViewModel.parseDomain(from: text) {
            let selectedServer = Pirtch.Entity.Server(domain: domain, instance: .init(domain: domain))
            if viewModel.filteredServers.contains(where: { $0 == selectedServer }) == false {
                viewModel.filteredServers.insert(selectedServer, at: 0)
            }
        }

        serversUpdated(viewModel)
    }
    
    // MARK: - Notifications
    @objc func keyboardWillShowNotification(_ notification: Notification) {
        
        guard let userInfo = notification.userInfo,
              let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber
        else { return }
        
        // inspired by https://stackoverflow.com/a/30245044
        UIView.animate(withDuration: duration.doubleValue, delay: 0, options: .curveEaseInOut) {
            self.view.layoutIfNeeded()
        }
    }
    
    @objc func keyboardWillHideNotification(_ notification: Notification) {
        
        guard let userInfo = notification.userInfo,
              let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber
        else { return }
        
        UIView.animate(withDuration: duration.doubleValue, delay: 0, options: .curveEaseInOut) {
            self.view.layoutIfNeeded()
        }
    }
}

// MARK: - OnboardingViewControllerAppearance
extension PirtchLoginViewController: OnboardingViewControllerAppearance { }

// MARK: - UITableViewDelegate
extension PirtchLoginViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let selectedServer = viewModel.filteredServers[indexPath.row]
        Task {
            await authenticationViewModel.logIn(on: selectedServer, withPresentationContextProvider: self)
        }
    }
}

// MARK: - PirtchLoginViewModelDelegate
extension PirtchLoginViewController: PirtchLoginViewModelDelegate {
    func serversUpdated(_ viewModel: PirtchLoginViewModel) {
        var snapshot = NSDiffableDataSourceSnapshot<PirtchLoginViewSection, Pirtch.Entity.Server>()
        
        snapshot.appendSections([PirtchLoginViewSection.servers])
        snapshot.appendItems(viewModel.filteredServers)

        DispatchQueue.main.async {
            self.dataSource?.applySnapshotUsingReloadData(snapshot)
            let numberOfResults = viewModel.filteredServers.count
            self.contentView.updateCorners(numberOfResults: numberOfResults)
        }
    }
}

// MARK: - ASWebAuthenticationPresentationContextProviding
extension PirtchLoginViewController: ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        return view.window!
    }
}
