// Crucible prototype entry point (the build orchestrator).
public class Main {
    public static void main(String[] args) {
        if (args.length > 0 && args[0].equals("--version")) {
            System.out.println("Crucible 0.1.0-proto");
        } else {
            System.out.println("Crucible: prototype ready");
        }
    }
}
