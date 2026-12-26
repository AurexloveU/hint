    //
    //  AppDelegate.swift
    //  Reminder
    //
    //  Created by Christopher Smith on 12/18/16.
    //  Copyright © 2016 Chris Smith. All rights reserved.
    //
    
    import Foundation
    import Cocoa
    import ServiceManagement
    
    
    @main
    class AppDelegate: NSObject, NSApplicationDelegate, NSMenuItemValidation {
        
        @IBOutlet var statusMenu: NSMenu!
        @IBOutlet var debugMenu: NSMenuItem!
        
        var aboutWindowController: NSWindowController!
        var notificationWindowController: NotificationWindowController!
        
        let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let settings = Settings(.standard)
        let scheduler = Scheduler()
        
        var quotes: QuoteCollection!
        var sound: NSSound?
        
        /* Lifecycle */
        
        func applicationDidFinishLaunching(_ aNotification: Notification) {
            
            let sb = NSStoryboard(name: "Main", bundle: nil)
            aboutWindowController = sb.instantiateController(withIdentifier: "AboutWindow") as! NSWindowController
            notificationWindowController = sb.instantiateController(withIdentifier: "NotificationWindow") as! NotificationWindowController
            
            loadText(settings.quoteType)
            loadSound(settings.soundType)

            configureStatusMenu()
            statusItem.button?.image = NSImage(named: "MenuBarIcon")
            statusItem.menu = statusMenu
            
            scheduler.schedule(settings.interval, block: self.notify)
        }
                
        /* Actions */
        
        @IBAction func actionDebugNotifyNow(_ sender: NSMenuItem) {
            notify()
        }
        
        @IBAction func actionAbout(_ sender: NSMenuItem) {
            NSApplication.shared.activate(ignoringOtherApps: true)
            aboutWindowController.showWindow(nil)
        }
        
        @IBAction func actionChangeInterval(_ sender: NSMenuItem) {
            changeInterval(sender.tag)
        }

        @objc private func actionChangeDisplayDuration(_ sender: NSMenuItem) {
            settings.displayDuration = sender.tag
        }
        
        @IBAction func actionPause(_ sender: NSMenuItem) {
            settings.pauseInterval = sender.tag
            scheduler.pause(sender.tag)
        }
        
        @IBAction func actionResume(_ sender: NSMenuItem) {
            settings.pauseInterval = 0
            scheduler.resume()
        }
        
        @IBAction func actionShuffle(_ sender: NSMenuItem) {
            toggleShuffle()
        }
        
        @IBAction func actionChangeText(_ sender: NSMenuItem) {
            loadText(QuoteType(tag: sender.tag)!)  // TODO error handling
        }
        
        @IBAction func actionChangeSound(_ sender: NSMenuItem) {
            loadSound(SoundType(tag: sender.tag)!)  // TODO error handling
        }
        
        @IBAction func actionChangeAutoLaunch(_ sender: NSMenuItem) {
            toggleAutoLaunch()
        }
        
        @IBAction func actionQuit(_ sender: AnyObject) {
            NSApplication.shared.terminate(self)
        }
        
        /* Menu */
        
        private func configureStatusMenu() {
            // Promote the storyboard's debug-only preview to a regular menu item.
            debugMenu.submenu = nil
            debugMenu.title = "Show Hint Now"
            debugMenu.target = self
            debugMenu.action = #selector(actionDebugNotifyNow)
            debugMenu.isHidden = false

            let menu = NSMenu(title: "Display Duration")
            for seconds in Settings.displayDurations {
                let title = seconds == 0 ? "Until Clicked" : "\(seconds) Seconds"
                let item = menu.addItem(withTitle: title, action: #selector(actionChangeDisplayDuration), keyEquivalent: "")
                item.target = self
                item.tag = seconds
            }
            let index = statusMenu.indexOfItem(withTitle: "Interval") + 1
            statusMenu.insertItem(withTitle: menu.title, action: nil, keyEquivalent: "", at: index).submenu = menu
        }

        func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
            
            if menuItem.action == #selector(self.actionDebugNotifyNow) {
                return quotes != nil && !notificationWindowController.animating

            } else if menuItem.action == #selector(self.actionChangeInterval) {
                menuItem.state = menuItem.tag == settings.interval ? .on : .off

            } else if menuItem.action == #selector(self.actionChangeDisplayDuration) {
                menuItem.state = menuItem.tag == settings.displayDuration ? .on : .off
                
            } else if menuItem.action == #selector(self.actionShuffle) {
                menuItem.state = settings.shuffle ? .on : .off
                
            } else if menuItem.action == #selector(self.actionChangeText) {
                menuItem.state = settings.quoteType.tag() == menuItem.tag ? .on : .off
                
            } else if menuItem.action == #selector(self.actionChangeSound) {
                menuItem.state = settings.soundType.tag() == menuItem.tag ? .on : .off
                
            } else if menuItem.action == #selector(self.actionChangeAutoLaunch) {
                menuItem.state = settings.autoLaunch ? .on : .off
                
            } else if menuItem.action == #selector(self.actionPause) {
                menuItem.state = scheduler.paused && menuItem.tag == settings.pauseInterval ? .on : .off
                
            } else if menuItem.action == #selector(self.actionResume) {
                return scheduler.paused
            }
            
            return true
        }
        
        
        /* Logic */
        
        func changeInterval(_ seconds: Int) {
            settings.interval = seconds
            scheduler.schedule(settings.interval, block: self.notify)
        }
        
        func toggleAutoLaunch() {
            settings.autoLaunch = !settings.autoLaunch
            SMLoginItemSetEnabled(Constants.launcherBundleIdentifier as CFString, settings.autoLaunch)
        }
        
        func toggleShuffle() {
            settings.shuffle = !settings.shuffle
            
            if settings.shuffle {
                quotes.shuffle()
            } else {
                quotes.unShuffle()
            }
        }
        
        func loadText(_ type: QuoteType) {
            
            guard let loaded = QuoteCollection(type: type) else {
                // TODO
                return
            }
            
            if settings.shuffle {
                loaded.shuffle()
            }
            
            settings.quoteType = type
            self.quotes = loaded
        }
        
        func loadSound(_ type: SoundType) {
            
            settings.soundType = type
            
            if type == .silent {
                self.sound = nil
            } else {
            
                guard let loaded = NSSound(soundType: type) else {
                    // TODO
                    return
                }

                self.sound = loaded
            }
        }
        
        func notify() {
            guard !notificationWindowController.animating, let quotes = quotes else { return }
            notificationWindowController.showWindowWithText(nil, quote: quotes.next(), duration: settings.displayDuration)
            self.sound?.stop()
            self.sound?.play()
        }
    }
