#include <packetlens/process.hpp>
#include <packetlens/decode/decoder.hpp>
#include <packetlens/output/text_formatter.hpp>

#include <ostream>

std::size_t packetlens::process(PacketSource& source, std::ostream& out, std::size_t limit) {
    const Decoder decoder;
    RawFrame frame;
    std::size_t count = 0;

    // Check the limit first: another read could block on a live source.
    while ((limit == 0 || count < limit) && source.receive(frame)) {
        ++count;
        out << TextFormatter::format(frame, decoder.decode(frame)) << "\n";
    }
    return count;
}
