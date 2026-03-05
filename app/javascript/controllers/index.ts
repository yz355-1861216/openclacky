import { Application } from "@hotwired/stimulus"

import ThemeController from "./theme_controller"
import DropdownController from "./dropdown_controller"
import SdkIntegrationController from "./sdk_integration_controller"
import ClipboardController from "./clipboard_controller"
import TomSelectController from "./tom_select_controller"
import FlatpickrController from "./flatpickr_controller"
import FlashController from "./flash_controller"
import ScrollAnimationController from "./scroll_animation_controller"
import SkillUploadController from "./skill_upload_controller"
import DownloadConfirmController from "./download_confirm_controller"
import FileTreeController from "./file_tree_controller"
import SkillSearchController from "./skill_search_controller"
import VersionDiffController from "./version_diff_controller"

const application = Application.start()

application.register("theme", ThemeController)
application.register("dropdown", DropdownController)
application.register("sdk-integration", SdkIntegrationController)
application.register("clipboard", ClipboardController)
application.register("tom-select", TomSelectController)
application.register("flatpickr", FlatpickrController)
application.register("flash", FlashController)
application.register("scroll-animation", ScrollAnimationController)
application.register("skill-upload", SkillUploadController)
application.register("download-confirm", DownloadConfirmController)
application.register("file-tree", FileTreeController)
application.register("skill-search", SkillSearchController)
application.register("version-diff", VersionDiffController)

window.Stimulus = application
