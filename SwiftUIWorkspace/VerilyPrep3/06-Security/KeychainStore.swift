//
//  KeychainStore.swift
//  VerilyPrep3
//
//  A real Keychain wrapper, not a stub. This is the answer to "where do you
//  store the refresh token?" and to the follow-up "show me".
//
//  Key decisions, all of which an interviewer will ask about:
//
//  1. `kSecClassGenericPassword`, one item per account, scoped by service.
//  2. `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly` — available to
//     background sync after the first unlock, never migrated to a new device,
//     never included in an iCloud backup restore to another device.
//  3. Update-then-add, because `SecItemAdd` returns `errSecDuplicateItem`
//     when the item exists.
//  4. No `print` of the secret, ever.
//
//  What this file deliberately does NOT do: biometric gating. See README.md.
//

import Foundation
import Security
import SwiftUI

enum VP3KeychainError: Error, Equatable {
    case unexpectedStatus(OSStatus)
    case encodingFailed
}

struct VP3KeychainStore {
    let service: String

    init(service: String = "com.siranli.SwiftUIWorkspace.verilyprep3") {
        self.service = service
    }

    // MARK: - Write

    func save(
        _ data: Data,
        account: String,
        accessibility: CFString = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
    ) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: accessibility
        ]

        let updateStatus = SecItemUpdate(
            query as CFDictionary,
            attributes as CFDictionary
        )

        if updateStatus == errSecItemNotFound {
            var addQuery = query
            addQuery.merge(attributes) { _, new in new }

            let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
            guard addStatus == errSecSuccess else {
                throw VP3KeychainError.unexpectedStatus(addStatus)
            }
        } else if updateStatus != errSecSuccess {
            throw VP3KeychainError.unexpectedStatus(updateStatus)
        }
    }

    func saveString(_ string: String, account: String) throws {
        guard let data = string.data(using: .utf8) else {
            throw VP3KeychainError.encodingFailed
        }
        try save(data, account: account)
    }

    // MARK: - Read

    func read(account: String) throws -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        if status == errSecItemNotFound {
            return nil
        }
        guard status == errSecSuccess else {
            throw VP3KeychainError.unexpectedStatus(status)
        }
        return item as? Data
    }

    func readString(account: String) throws -> String? {
        guard let data = try read(account: account) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    // MARK: - Delete

    func delete(account: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw VP3KeychainError.unexpectedStatus(status)
        }
    }

    func deleteAll() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw VP3KeychainError.unexpectedStatus(status)
        }
    }
}

// MARK: - Demo

struct VP3KeychainDemoView: View {
    private let store = VP3KeychainStore()

    @State private var secret = ""
    @State private var status = "Nothing loaded."

    var body: some View {
        List {
            Section("What the code does") {
                Text("Saves the value under a generic-password item, accessible after first unlock and never migrated to another device.")
                    .font(.caption)
                Text("Try Save, then Delete, then Load. The value does not appear anywhere else on disk.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Secret") {
                SecureField("Value", text: $secret)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            Section("Actions") {
                Button("Save") {
                    do {
                        try store.saveString(secret, account: "demo-secret")
                        status = "Saved \(secret.count) character(s)."
                    } catch {
                        status = "Save failed: \(error)"
                    }
                }

                Button("Load") {
                    do {
                        if let value = try store.readString(account: "demo-secret") {
                            secret = value
                            status = "Loaded \(value.count) character(s)."
                        } else {
                            status = "No value stored."
                        }
                    } catch {
                        status = "Load failed: \(error)"
                    }
                }

                Button("Delete", role: .destructive) {
                    do {
                        try store.delete(account: "demo-secret")
                        secret = ""
                        status = "Deleted."
                    } catch {
                        status = "Delete failed: \(error)"
                    }
                }
            }

            Section("Status") {
                Text(status)
                    .font(.caption.monospaced())
            }
        }
        .navigationTitle("Keychain")
    }
}

#Preview("Keychain") {
    NavigationStack {
        VP3KeychainDemoView()
    }
}
