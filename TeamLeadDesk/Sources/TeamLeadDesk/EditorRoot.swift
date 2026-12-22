import SwiftUI

struct EditorRoot: View {
    let route: EditorRoute
    @EnvironmentObject private var store: AppStore

    @ViewBuilder
    var body: some View {
        switch route.kind {
        case .teamMember(let member):
            TeamMemberEditor(member: member)
        case .oneOnOne(let record, let memberID):
            OneOnOneEditor(record: record, defaultMemberID: memberID)
        case .meeting(let meeting, let templateID):
            MeetingEditor(meeting: meeting, templateID: templateID)
        case .action(let action, let meetingID, let oneOnOneID):
            ActionEditor(action: action, meetingID: meetingID, oneOnOneID: oneOnOneID)
        case .note(let note):
            NoteEditor(note: note)
        case .metricDefinition(let definition):
            MetricDefinitionEditor(definition: definition)
        case .metricEntry(let definition):
            MetricEntryEditor(definition: definition)
        }
    }
}
