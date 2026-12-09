"""Static sanity audit for the SwiftUI sources (no compiler on Windows).

Checks: brace balance, duplicate top-level type declarations, and references to
Capitalised identifiers that are neither declared in the project nor part of a
whitelist of Apple framework types.
"""
import collections
import glob
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "FamilyRecipes")

FRAMEWORK = set("""
String Int Double Float Bool CGFloat CGSize CGPoint CGRect
Color Font Image Text VStack HStack ZStack ScrollView LazyVStack LazyVGrid LazyHStack
List Form Section NavigationStack NavigationLink NavigationSplitView Toolbar
Button Toggle Picker DatePicker TextField SecureField Slider Stepper Label Link Group
AnyView Spacer Divider ProgressView Menu TabView Tab Alert Sheet ConfirmationDialog
GeometryReader RoundedRectangle Circle Capsule Rectangle LinearGradient Gradient
EdgeInsets Alignment Animation DispatchQueue Task MainActor ObservableObject
Published StateObject State Binding Environment EnvironmentObject AppStorage Scene
WindowGroup App ScenePhase UserDefaults URL URLRequest URLSession HTTPURLResponse
JSONDecoder JSONEncoder DateFormatter ISO8601DateFormatter Calendar Date UUID
TimeInterval Data Character Array Dictionary Set Optional Result Error LocalizedError
Decodable Encodable Codable Identifiable Hashable Equatable Comparable CaseIterable
Sendable AsyncImage FileImporter PickerStyle TextFieldStyle ButtonStyle LabelStyle
ViewBuilder ToolbarItem ToolbarItemGroup TitleDisplayMode ListStyle
ScrollDismissesKeyboard SafeAreaInset KeyboardShortcut ToggleStyle AnyTransition
ContentUnavailableView RefreshAction ShareLink ImageRenderer UIPasteboard UIImage
UIScreen UIContentSizeCategory UIFont UIColor NSLocalizedString MutableCollection
Range ClosedRange Sequence Collection EquatableView ViewModifier PreferenceKey
EnvironmentValues Transaction Timer Never Void EmptyView TupleView
_ConditionalContent PropertyWrapper DynamicProperty NumberFormatter Formatter
ByteCountFormatter NSObject NSPredicate Bundle ProcessInfo URLCredential
URLProtectionSpace URLAuthenticationChallenge URLCache Locale NotificationCenter
NumberFormatter Style TextAlignment HorizontalAlignment VerticalAlignment
Axis Edge UnitPoint View Modifier Shape InsettableShape Path StrokeStyle
ContentMode ImageRenderer LineLimit TruncationMode Font Weight Design
Animatable Spring AnimationCurve SymbolVariants TextInputAutocapitalization
SubmitLabel TextCase TextSelection TextFieldStyle PlainButtonStyle
ButtonRole ToolbarPlacement NavigationBarItem MenuStyle MenuOrder
ScrollViewProxy ScrollViewReader Namespace Gesture TapGesture DragGesture
LongPressGesture MagnificationGesture SimultaneousGesture SequenceGesture
MatchedGeometryProperties AppStorage PropertyListDecoder PropertyListEncoder
KVOError CGFloatLiteral SetAlgebra ExpressibleByStringLiteral
NSRange UTF8 DecodingError EncodingError URLError URLErrorCode
""".split())

WORD = re.compile(r"(?<![\w.$])([A-Z][A-Za-z0-9_]{2,})")
DECL = re.compile(r"\b(?:struct|class|enum|protocol|typealias|actor)\s+([A-Za-z_]\w*)")
CASE = re.compile(r"\bcase\s+([A-Za-z_]\w*)")
FUNC = re.compile(r"^\s*(?:@\w+\s+)*(?:static\s+|private\s+|public\s+|fileprivate\s+)*(?:let|var|func)\s+([A-Za-z_]\w*)", re.M)


def strip(text: str) -> str:
    text = re.sub(r"//[^\n]*", "", text)
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r'"(?:[^"\\\n]|\\.)*"', '""', text)
    return text


def main() -> None:
    files = sorted(glob.glob(os.path.join(SRC, "*.swift")))
    declared = set()
    sources = {}
    for path in files:
        raw = open(path, encoding="utf-8").read()
        sources[path] = strip(raw)
        declared.update(DECL.findall(raw))
        declared.update(CASE.findall(raw))
        declared.update(FUNC.findall(raw))

    problems = 0
    for path, body in sources.items():
        name = os.path.basename(path)
        balance = body.count("{") - body.count("}")
        if balance:
            print(f"BRACE  {name}: {balance:+d}")
            problems += 1

    dupes = [t for t, n in collections.Counter(
        t for path in files for t in DECL.findall(open(path, encoding="utf-8").read())
    ).items() if n > 1]
    if dupes:
        print("DUP TYPES:", ", ".join(sorted(dupes)))
        problems += 1

    unknown = collections.Counter()
    for body in sources.values():
        for token in WORD.findall(body):
            if token not in declared and token not in FRAMEWORK:
                unknown[token] += 1
    for token, count in sorted(unknown.items(), key=lambda kv: (-kv[1], kv[0])):
        print(f"UNRESOLVED {count:4d}  {token}")
        problems += 1

    print(f"\nfiles={len(files)} declared={len(declared)} issues={problems}")


if __name__ == "__main__":
    main()
