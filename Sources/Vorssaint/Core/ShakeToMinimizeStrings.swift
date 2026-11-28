// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

/// Strings for the shake-to-minimize option on the Switcher page.
struct ShakeToMinimizeStrings {
    let title: String
    let enable: String
    let caption: String

    /// Words Settings search answers with, read by the coverage test.
    var searchKeywords: [String] {
        [title, enable, caption]
    }

    static func localized(_ language: AppLanguage) -> ShakeToMinimizeStrings {
        switch language {
        case .enUS:
            return .init(title: "Window Shake",
                         enable: "Shake a window to minimize the others",
                         caption: "Drag a window back and forth on one display to send its other windows to the Dock.")
        case .ptBR:
            return .init(title: "Balançar janela",
                         enable: "Balance uma janela para minimizar as outras",
                         caption: "Arraste uma janela de um lado para o outro em uma tela para enviar as outras ao Dock.")
        case .tr:
            return .init(title: "Pencereyi salla",
                         enable: "Diğerlerini küçültmek için pencereyi salla",
                         caption: "Bir ekranda pencereyi ileri geri sürükleyerek diğer pencereleri Dock'a gönderin.")
        case .ru:
            return .init(title: "Встряхивание окна",
                         enable: "Встряхните окно, чтобы свернуть остальные",
                         caption: "Покачайте окно на одном экране, чтобы отправить остальные окна в Dock.")
        case .es:
            return .init(title: "Agitar la ventana",
                         enable: "Agita una ventana para minimizar las demás",
                         caption: "Mueve una ventana de un lado a otro en una pantalla para enviar las demás al Dock.")
        case .sk:
            return .init(title: "Zatrasenie okna",
                         enable: "Zatrasením okna minimalizujete ostatné",
                         caption: "Potiahnutím okna na jednom displeji tam a späť odošlete ostatné okná do Docku.")
        case .de:
            return .init(title: "Fenster schütteln",
                         enable: "Fenster schütteln, um andere zu minimieren",
                         caption: "Ein Fenster auf einem Bildschirm hin und her ziehen, um die übrigen Fenster ins Dock zu legen.")
        case .fr:
            return .init(title: "Secouer une fenêtre",
                         enable: "Secouer une fenêtre pour réduire les autres",
                         caption: "Faites aller et venir une fenêtre sur un écran pour envoyer les autres dans le Dock.")
        case .it:
            return .init(title: "Scuoti la finestra",
                         enable: "Scuoti una finestra per ridurre le altre",
                         caption: "Fai oscillare una finestra su uno schermo per mandare le altre nel Dock.")
        case .ja:
            return .init(title: "ウィンドウを揺らす",
                         enable: "ウィンドウを揺らして他を最小化",
                         caption: "同じディスプレイ上でウィンドウを左右に揺らすと、ほかのウィンドウが Dock に収まります。")
        case .ko:
            return .init(title: "창 흔들기",
                         enable: "창을 흔들어 다른 창 최소화",
                         caption: "같은 디스플레이에서 창을 좌우로 흔들면 다른 창이 Dock으로 들어갑니다.")
        case .uk:
            return .init(title: "Струшування вікна",
                         enable: "Струсіть вікно, щоб згорнути інші",
                         caption: "Покачайте вікно на одному екрані, щоб відправити інші вікна в Dock.")
        case .zhHans:
            return .init(title: "窗口摇晃",
                         enable: "摇晃窗口最小化其他窗口",
                         caption: "在同一块屏幕上左右摇晃窗口，把其他窗口收进程序坞。")
        case .zhTW:
            return .init(title: "視窗搖晃",
                         enable: "搖晃視窗最小化其他視窗",
                         caption: "在同一螢幕上左右搖晃視窗，把其他視窗收進 Dock。")
        case .zhHK:
            return .init(title: "視窗搖晃",
                         enable: "搖晃視窗最小化其他視窗",
                         caption: "在同一螢幕上左右搖晃視窗，把其他視窗收進 Dock。")
        }
    }
}
