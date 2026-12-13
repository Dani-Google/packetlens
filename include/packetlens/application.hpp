#ifndef APPLICATION_HPP
#define APPLICATION_HPP

#include <packetlens/cli/cli_options.hpp>

namespace packetlens {
    /**
     * @brief Chooses the packet source and runs the processing loop on it
     */
    class Application{
    public:
        /**
         * @param options Parsed command-line options
         * @return Exit code (0 for success, non-zero for errors)
         */
        int run(const CliOptions& options);
    };
}

#endif
