import Foundation
import ServiceManagement

struct LoginItemService {
    var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    var statusDescription: String {
        switch SMAppService.mainApp.status {
        case .enabled:
            return "O app vai abrir automaticamente quando você iniciar sessão no macOS."
        case .requiresApproval:
            return "O macOS pediu aprovação. Confira Ajustes do Sistema > Geral > Itens de Início."
        case .notRegistered:
            return "O app não está configurado para abrir ao iniciar sessão."
        case .notFound:
            return "O macOS não encontrou este app como item de início. Tente executar o app pelo bundle gerado."
        @unknown default:
            return "Status de início automático desconhecido pelo macOS."
        }
    }

    func setEnabled(_ enabled: Bool) throws {
        if enabled {
            guard SMAppService.mainApp.status != .enabled else {
                return
            }

            try SMAppService.mainApp.register()
        } else {
            guard SMAppService.mainApp.status != .notRegistered else {
                return
            }

            try SMAppService.mainApp.unregister()
        }
    }
}
